#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <queue>
#include <stdexcept>
#include <string>
#include <string_view>
#include <sys/resource.h>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

using Mon = std::uint64_t;
constexpr Mon exponent_mask = (Mon{1} << 56) - 1;
constexpr Mon guards = 0x81020408102040ULL;
int variable_count;
int modulus;
std::uint64_t reciprocal;
std::uint64_t coefficient_updates = 0;
std::uint64_t symbolic_rows = 0;
std::uint64_t processed_pairs = 0;
std::uint64_t frobenius_products = 0;
std::uint64_t frobenius_term_products = 0;
std::size_t maximum_columns = 0;

int degree(Mon m) { return static_cast<int>(m >> 56); }

bool before(Mon a, Mon b) {
    if (degree(a) != degree(b)) return degree(a) > degree(b);
    return (a & exponent_mask) < (b & exponent_mask);
}

bool divides(Mon divisor, Mon term) {
    return ((((term & exponent_mask) | guards) - (divisor & exponent_mask)) & guards) == guards;
}

Mon product_mon(Mon a, Mon b) {
    if (degree(a) + degree(b) >= 64) throw std::runtime_error("monomial degree limit");
    return a + b;
}

Mon least_common_multiple(Mon a, Mon b) {
    Mon exponents = 0;
    int total_degree = 0;
    for (int i = 0; i < variable_count; ++i) {
        const int shift = 7 * i;
        const int exponent = std::max((a >> shift) & 127, (b >> shift) & 127);
        exponents |= static_cast<Mon>(exponent) << shift;
        total_degree += exponent;
    }
    if (total_degree >= 64) throw std::runtime_error("pair degree limit");
    return exponents | (static_cast<Mon>(total_degree) << 56);
}

int mod(std::int64_t value) {
    const int result = value % modulus;
    return result < 0 ? result + modulus : result;
}

int subtract_product(int value, int scale, int factor) {
    const auto positive = std::uint32_t(value) + std::uint32_t(modulus-scale)*factor;
    const auto quotient = (std::uint64_t(positive)*reciprocal) >> 32;
    int residue = positive - quotient*modulus;
    return residue >= modulus ? residue-modulus : residue;
}

int inverse(int a) {
    int value = 1;
    for (int exponent = modulus - 2; exponent; exponent >>= 1) {
        if (exponent & 1) value = mod(std::int64_t(value) * a);
        a = mod(std::int64_t(a) * a);
    }
    return value;
}

struct ProjectionStats {
    std::size_t quotient_dimension = 0;
    int relation_degree = -1;
    int cut_degree = -1;
    std::uint64_t matrix_updates = 0;
};

// Berlekamp–Massey proposes a monic recurrence from a scalar sequence.
// The returned coefficients are in ascending degree order.
std::vector<int> scalar_relation(const std::vector<int> &sequence) {
    std::vector<int> connection{1}, previous{1};
    std::size_t order = 0, delay = 1;
    int previous_discrepancy = 1;
    for (std::size_t k = 0; k < sequence.size(); ++k) {
        std::uint64_t sum = 0;
        for (std::size_t i = 0; i < connection.size(); ++i)
            sum += std::uint64_t(connection[i]) * sequence[k-i];
        const int discrepancy = sum % modulus;
        if (discrepancy) {
            const auto saved = connection;
            const int scale = mod(std::int64_t(discrepancy)*inverse(previous_discrepancy));
            connection.resize(std::max(connection.size(),previous.size()+delay));
            for (std::size_t i = 0; i < previous.size(); ++i)
                connection[i+delay] = subtract_product(connection[i+delay],scale,previous[i]);
            if (2*order <= k) {
                order = k+1-order;
                previous = saved;
                previous_discrepancy = discrepancy;
                delay = 0;
            }
        }
        ++delay;
    }
    connection.resize(order+1);
    return std::vector<int>(connection.rbegin(),connection.rend());
}

std::vector<int> field_gcd(std::vector<int> relation) {
    std::vector<int> field_polynomial(modulus+1);
    field_polynomial[1] = modulus-1;
    field_polynomial[modulus] = 1;
    while (!relation.empty()) {
        const int leading_inverse = inverse(relation.back());
        while (field_polynomial.size() >= relation.size()) {
            const auto shift = field_polynomial.size()-relation.size();
            const int scale = mod(std::int64_t(field_polynomial.back())*leading_inverse);
            for (std::size_t i = 0; i < relation.size(); ++i)
                field_polynomial[i+shift] = subtract_product(field_polynomial[i+shift],scale,relation[i]);
            while (!field_polynomial.empty() && !field_polynomial.back()) field_polynomial.pop_back();
        }
        field_polynomial.swap(relation);
    }
    return field_polynomial;
}

struct Term {
    Mon monomial;
    int coefficient;
};

using Polynomial = std::vector<Term>;

void normalize(Polynomial &poly) {
    if (poly.empty()) return;
    const int scale = inverse(poly.front().coefficient);
    for (Term &term : poly) term.coefficient = mod(std::int64_t(term.coefficient) * scale);
}

struct Element {
    Polynomial poly;
    int sugar;
};

struct Pair {
    int first;
    int second;
    Mon lcm;
    int sugar;
};

struct LaterPair {
    bool operator()(const Pair &a, const Pair &b) const {
        if (a.sugar != b.sugar) return a.sugar > b.sugar;
        if (a.lcm != b.lcm) return before(b.lcm, a.lcm);
        return std::pair(a.first, a.second) > std::pair(b.first, b.second);
    }
};

struct LaterMonomial {
    bool operator()(Mon a, Mon b) const { return before(b, a); }
};

struct Reducer {
    int index;
    Mon multiplier;
};

class Basis {
    std::vector<Element> basis;
    std::vector<int> active;
    std::vector<Pair> pairs;
    bool unit = false;

    int reducer(Mon lead, int except = -1) const {
        for (int i : active)
            if (i != except && divides(basis[i].poly.front().monomial,lead)) return i;
        return -1;
    }

    Polynomial remainder(const Polynomial &poly, int except = -1) const {
        struct Less {
            bool operator()(Mon a, Mon b) const { return before(a,b); }
        };
        std::map<Mon, int, Less> pending;
        for (const Term &t : poly) pending[t.monomial] = t.coefficient;
        Polynomial out;
        while (!pending.empty()) {
            const auto [lead, coefficient] = *pending.begin();
            pending.erase(pending.begin());
            if (!coefficient) continue;
            const int i = reducer(lead,except);
            if (i == -1) {
                out.push_back({lead,coefficient});
                continue;
            }
            const auto &source = basis[i].poly;
            const Mon multiplier = lead - source.front().monomial;
            for (std::size_t j = 1; j < source.size(); ++j) {
                const auto &term = source[j];
                auto &value = pending[product_mon(multiplier, term.monomial)];
                value = subtract_product(value,coefficient,term.coefficient);
                ++coefficient_updates;
            }
        }
        return out;
    }

    void append(Polynomial poly, int sugar) {
        if (poly.empty() || unit) return;
        normalize(poly);
        const Mon lead = poly.front().monomial;
        if (lead == 0) {
            unit = true;
            basis = {{std::move(poly), sugar}};
            active = {0};
            pairs.clear();
            return;
        }
        const int index = basis.size();
        // Gebauer–Möller update. Minimal LCMs with the new leading term
        // suffice; coprime pairs participate in the filter without a row.
        std::vector<Pair> candidates;
        for (int i : active) {
            const Mon old = basis[i].poly.front().monomial;
            const Mon common = least_common_multiple(old,lead);
            const int next_sugar = std::max(basis[i].sugar+degree(common)-degree(old),
                                            sugar+degree(common)-degree(lead));
            candidates.push_back({i,index,common,next_sugar});
        }
        const auto coprime = [&](const Pair &pair) {
            return degree(pair.lcm) == degree(basis[pair.first].poly.front().monomial)+degree(lead);
        };
        std::sort(candidates.begin(),candidates.end(),[&](const Pair &a,const Pair &b) {
            if (degree(a.lcm)!=degree(b.lcm)) return degree(a.lcm)<degree(b.lcm);
            if (coprime(a)!=coprime(b)) return coprime(a);
            return a.first<b.first;
        });
        pairs.erase(std::remove_if(pairs.begin(),pairs.end(),[&](const Pair &pair) {
            return divides(lead,pair.lcm) &&
                   least_common_multiple(basis[pair.first].poly.front().monomial,lead)!=pair.lcm &&
                   least_common_multiple(basis[pair.second].poly.front().monomial,lead)!=pair.lcm;
        }),pairs.end());
        std::vector<Mon> minimal;
        for (const auto &pair : candidates) {
            if (std::any_of(minimal.begin(),minimal.end(),[&](Mon m){return divides(m,pair.lcm);})) continue;
            minimal.push_back(pair.lcm);
            if (!coprime(pair)) pairs.push_back(pair);
        }
        active.erase(std::remove_if(active.begin(),active.end(),[&](int i) {
            return divides(lead,basis[i].poly.front().monomial);
        }),active.end());
        basis.push_back({std::move(poly),sugar});
        const auto at = std::find_if(active.begin(),active.end(),[&](int i) {
            return basis[i].poly.size()>basis[index].poly.size();
        });
        active.insert(at,index);
    }

    void reduce_batch(const std::vector<Pair> &batch, int sugar) {
        std::priority_queue<Mon,std::vector<Mon>,LaterMonomial> pending;
        std::unordered_set<Mon> seen;
        std::unordered_map<Mon,std::size_t> columns;
        std::vector<Mon> ordered_columns;
        std::vector<Reducer> reducers;
        auto record = [&](Mon monomial) {
            if (seen.insert(monomial).second) pending.push(monomial);
        };
        auto add_tail = [&](int index, Mon multiplier) {
            const auto &terms = basis[index].poly;
            for (std::size_t j = 1; j < terms.size(); ++j)
                record(product_mon(multiplier,terms[j].monomial));
        };
        for (const Pair &pair : batch) {
            add_tail(pair.first,pair.lcm-basis[pair.first].poly.front().monomial);
            add_tail(pair.second,pair.lcm-basis[pair.second].poly.front().monomial);
        }
        while (!pending.empty()) {
            const Mon monomial = pending.top();
            pending.pop();
            const int index = reducer(monomial);
            columns.emplace(monomial,ordered_columns.size());
            ordered_columns.push_back(monomial);
            if (index == -1) {
                reducers.push_back({-1,0});
            } else {
                const Mon shift = monomial-basis[index].poly.front().monomial;
                reducers.push_back({index,shift});
                add_tail(index,shift);
                ++symbolic_rows;
            }
        }
        maximum_columns = std::max(maximum_columns,ordered_columns.size());
        using Row = std::vector<std::pair<std::size_t,int>>;
        std::vector<Row> pivot_tails(ordered_columns.size());
        std::vector<bool> new_pivot(ordered_columns.size());
        for (std::size_t i = 0; i < reducers.size(); ++i) {
            const auto [index,shift] = reducers[i];
            if (index == -1) continue;
            const auto &terms = basis[index].poly;
            for (std::size_t j = 1; j < terms.size(); ++j)
                pivot_tails[i].emplace_back(columns.at(product_mon(shift,terms[j].monomial)),terms[j].coefficient);
        }
        std::vector<Polynomial> additions;
        std::vector<int> dense(ordered_columns.size());
        auto load_tail = [&](int index,Mon shift,int sign) {
            const auto &terms = basis[index].poly;
            for (std::size_t j = 1; j < terms.size(); ++j) {
                auto &value = dense[columns.at(product_mon(shift,terms[j].monomial))];
                value = mod(value+sign*terms[j].coefficient);
            }
        };
        for (const Pair &pair : batch) {
            std::fill(dense.begin(),dense.end(),0);
            load_tail(pair.first,pair.lcm-basis[pair.first].poly.front().monomial,1);
            load_tail(pair.second,pair.lcm-basis[pair.second].poly.front().monomial,-1);
            Row remaining;
            for (std::size_t i = 0; i < dense.size(); ++i) {
                const int coefficient = dense[i];
                if (!coefficient) continue;
                if (reducers[i].index == -1 && !new_pivot[i]) {
                    remaining.emplace_back(i,coefficient);
                } else {
                    for (const auto &[target,value] : pivot_tails[i])
                        dense[target] = subtract_product(dense[target],coefficient,value);
                    coefficient_updates += pivot_tails[i].size();
                }
            }
            if (!remaining.empty()) {
                const auto lead = remaining.front().first;
                const int scale = inverse(remaining.front().second);
                Polynomial poly;
                for (const auto &[column,value] : remaining) {
                    const int scaled = mod(std::int64_t(value)*scale);
                    poly.push_back({ordered_columns[column],scaled});
                    if (column != lead) pivot_tails[lead].emplace_back(column,scaled);
                }
                new_pivot[lead] = true;
                additions.push_back(std::move(poly));
            }
        }
        for (Polynomial &poly : additions) {
            poly = remainder(poly);
            append(std::move(poly),sugar);
        }
    }

    Polynomial multiply_mod(const Polynomial &left, const Polynomial &right) const {
        std::unordered_map<Mon,int> sums;
        for (const auto &a : left) {
            for (const auto &b : right) {
                auto &value = sums[product_mon(a.monomial,b.monomial)];
                value = subtract_product(value,modulus-a.coefficient,b.coefficient);
            }
        }
        ++frobenius_products;
        frobenius_term_products += left.size()*right.size();
        Polynomial product;
        for (const auto &[monomial,value] : sums)
            if (value) product.push_back({monomial,value});
        std::sort(product.begin(),product.end(),[](const Term &a,const Term &b) {
            return before(a.monomial,b.monomial);
        });
        return remainder(product);
    }

public:
    void insert(const Polynomial &poly) {
        append(remainder(poly),poly.empty() ? 0 : degree(poly.front().monomial));
    }

    void solve() {
        constexpr std::size_t batch_limit = 96;
        int previous_sugar = -1;
        const bool trace = std::getenv("NORM_F4_TRACE") != nullptr;
        while (!pairs.empty() && !unit) {
            std::sort(pairs.begin(),pairs.end(),LaterPair{});
            const int sugar = pairs.back().sugar;
            if (trace && sugar != previous_sugar) {
                std::cerr << "degree " << sugar << ", active " << active.size()
                          << ", pairs " << pairs.size() << '\n';
                previous_sugar = sugar;
            }
            std::vector<Pair> batch;
            while (!pairs.empty() && pairs.back().sugar == sugar && batch.size() < batch_limit) {
                batch.push_back(pairs.back());
                pairs.pop_back();
            }
            if (!batch.empty()) {
                processed_pairs += batch.size();
                reduce_batch(batch,sugar);
            }
        }
    }

    bool add_projected_field_cut(int coordinate, ProjectionStats &stats) {
        if (unit) return false;
        constexpr std::size_t max_dimension = 900;
        const Mon variable = (Mon{1}<<56)|(Mon{1}<<(7*coordinate));
        std::vector<Mon> monomials{0};
        std::unordered_map<Mon,std::size_t> index{{0,0}};
        for (std::size_t j = 0; j < monomials.size(); ++j) {
            if (degree(monomials[j]) == 63) return false;
            for (int i = 0; i < variable_count; ++i) {
                const Mon next = product_mon(monomials[j],(Mon{1}<<56)|(Mon{1}<<(7*i)));
                if (index.contains(next) || reducer(next) != -1) continue;
                if (monomials.size() == max_dimension) return false;
                index.emplace(next,monomials.size());
                monomials.push_back(next);
            }
        }
        const auto dimension = monomials.size();
        stats.quotient_dimension = dimension;
        using Column = std::vector<std::pair<std::size_t,int>>;
        std::vector<Column> multiply(dimension);
        for (std::size_t j = 0; j < dimension; ++j) {
            for (const Term &term : remainder({{product_mon(monomials[j],variable),1}}))
                multiply[j].emplace_back(index.at(term.monomial),term.coefficient);
        }

        // Both fixed linear functionals share one sequence of power vectors.
        // A scalar recurrence is used only if it annihilates the full vector.
        std::array<std::vector<int>,2> weights, samples;
        std::array<std::uint32_t,2> seeds{62046627u,420915u};
        for (std::size_t observer = 0; observer < weights.size(); ++observer) {
            auto &state = seeds[observer];
            weights[observer].reserve(dimension);
            samples[observer].reserve(2*dimension);
            for (std::size_t i = 0; i < dimension; ++i) {
                state = 1664525u*state+1013904223u;
                weights[observer].push_back(state % modulus);
            }
        }
        std::vector<std::vector<int>> powers;
        powers.reserve(dimension+1);
        std::vector<int> power(dimension);
        std::vector<std::uint64_t> accum(dimension);
        power.front() = 1;
        for (std::size_t k = 0; k < 2*dimension; ++k) {
            if (k <= dimension) powers.push_back(power);
            for (std::size_t observer = 0; observer < weights.size(); ++observer) {
                std::uint64_t dot = 0;
                for (std::size_t j = 0; j < dimension; ++j)
                    dot += std::uint64_t(weights[observer][j])*power[j];
                samples[observer].push_back(dot % modulus);
            }
            if (k+1 == 2*dimension) break;
            std::fill(accum.begin(),accum.end(),0);
            for (std::size_t j = 0; j < dimension; ++j) {
                if (!power[j]) continue;
                stats.matrix_updates += multiply[j].size();
                for (const auto &[i,coefficient] : multiply[j])
                    accum[i] += std::uint64_t(power[j])*coefficient;
            }
            for (std::size_t i = 0; i < dimension; ++i) power[i] = accum[i] % modulus;
        }

        for (const auto &sequence : samples) {
            auto relation = scalar_relation(sequence);
            if (relation.size() > powers.size()) continue;
            std::vector<std::uint64_t> residual(dimension);
            for (std::size_t i = 0; i < relation.size(); ++i)
                for (std::size_t j = 0; j < dimension; ++j)
                    residual[j] += std::uint64_t(relation[i])*powers[i][j];
            if (std::any_of(residual.begin(),residual.end(),[](auto coefficient) {
                return coefficient % modulus != 0;
            })) continue;

            stats.relation_degree = relation.size()-1;
            // The verified relation belongs to the geometric ideal. Bézout's
            // identity makes the gcd equivalent to adjoining X^p-X.
            const auto gcd = field_gcd(std::move(relation));
            if (gcd.size() > 64) return false;
            stats.cut_degree = gcd.size()-1;
            Polynomial cut;
            for (std::size_t i = gcd.size(); i-- > 0;)
                if (gcd[i]) cut.push_back({i*variable,gcd[i]});
            insert(cut);
            solve();
            return true;
        }
        return false;
    }

    void cut_by_rational_field(int projected_coordinate = -1) {
        for (int i = variable_count-1; i >= 0 && !unit; --i) {
            if (i == projected_coordinate) continue;
            const Mon monomial = (Mon{1}<<56)|(Mon{1}<<(7*i));
            Polynomial variable = {{monomial,1}};
            Polynomial relation;
            if (modulus<64) {
                relation = {{modulus*monomial,1},{monomial,modulus-1}};
            } else {
                Polynomial power = {{0,1}};
                Polynomial base = remainder(variable);
                for (int exponent=modulus; exponent; exponent>>=1) {
                    if (exponent&1) power = multiply_mod(power,base);
                    if (exponent>1) base = multiply_mod(base,base);
                }
                bool combined = false;
                for (Term &term : power) {
                    if (term.monomial==monomial) {
                        term.coefficient = mod(term.coefficient-1);
                        combined = true;
                    }
                }
                power.erase(std::remove_if(power.begin(),power.end(),[](const Term &term) {
                    return !term.coefficient;
                }), power.end());
                if (!combined) power.push_back({monomial,modulus-1});
                std::sort(power.begin(),power.end(),[](const Term &a,const Term &b) {
                    return before(a.monomial,b.monomial);
                });
                relation = std::move(power);
            }
            relation = remainder(relation);
            if (!relation.empty()) {
                const int sugar = degree(relation.front().monomial);
                append(std::move(relation),sugar);
                solve();
            }
        }
    }

    std::vector<Polynomial> reduced() const {
        if (unit) return {{{0,1}}};
        std::vector<Polynomial> output;
        for (int i : active) output.push_back(remainder(basis[i].poly,i));
        return output;
    }
};

bool is_prime(int value) {
    for (int divisor = 2; divisor*divisor <= value; ++divisor)
        if (value % divisor == 0) return false;
    return true;
}

long peak_rss_kib() {
    // Linux VmHWM tracks this executable's resident memory after exec.
    std::ifstream status("/proc/self/status");
    std::string line;
    while (std::getline(status,line)) {
        if (line.starts_with("VmHWM:")) return std::stol(line.substr(6));
    }
    rusage stats{};
    if (getrusage(RUSAGE_SELF,&stats) != 0) return -1;
#ifdef __APPLE__
    return stats.ru_maxrss / 1024;
#else
    return stats.ru_maxrss;
#endif
}

int main(int argc, char **argv) {
    try {
        const std::string_view mode = argc == 2 ? argv[1] : "";
        const bool projected = mode == "--rational-projected";
        const bool rational = mode == "--rational" || projected;
        if (argc != 1 && !rational) throw std::runtime_error("unknown argument");
        int count;
        if (!(std::cin >> modulus >> variable_count >> count) ||
            modulus < 3 || modulus > 65521 || !is_prime(modulus) ||
            variable_count < 1 || variable_count > 8 || count < 1)
            throw std::runtime_error("invalid ring header");
        reciprocal = (std::uint64_t{1} << 32)/modulus;
        Basis basis;
        for (int i = 0; i < count; ++i) {
            int n;
            if (!(std::cin >> n) || n < 0) throw std::runtime_error("invalid polynomial size");
            Polynomial poly;
            for (int j = 0; j < n; ++j) {
                int coefficient, total = 0;
                if (!(std::cin >> coefficient)) throw std::runtime_error("missing coefficient");
                Mon monomial = 0;
                for (int k = 0; k < variable_count; ++k) {
                    int e;
                    if (!(std::cin >> e) || e < 0 || e >= 64)
                        throw std::runtime_error("invalid exponent");
                    monomial |= static_cast<Mon>(e) << (7*k);
                    total += e;
                }
                if (total >= 64 || coefficient <= 0 || coefficient >= modulus)
                    throw std::runtime_error("invalid term");
                poly.push_back({monomial | (static_cast<Mon>(total) << 56),coefficient});
            }
            std::sort(poly.begin(),poly.end(),[](const Term &a,const Term &b){return before(a.monomial,b.monomial);});
            if (std::adjacent_find(poly.begin(),poly.end(),[](const Term &a,const Term &b) {
                return a.monomial == b.monomial;
            }) != poly.end()) throw std::runtime_error("duplicate monomial");
            basis.insert(poly);
        }
        std::string extra;
        if (std::cin >> extra) throw std::runtime_error("trailing input");
        basis.solve();
        const auto geometric = basis.reduced();
        const auto geom_updates = coefficient_updates;
        const auto geom_rows = symbolic_rows;
        const auto geom_pairs = processed_pairs;
        const auto geom_columns = maximum_columns;
        ProjectionStats projection;
        const int last_coordinate = variable_count-1;
        const bool used_projection = projected && basis.add_projected_field_cut(last_coordinate,projection);
        if (rational) basis.cut_by_rational_field(used_projection ? last_coordinate : -1);
        const auto output = basis.reduced();
        std::cout << output.size() << ' ' << coefficient_updates << ' ' << symbolic_rows
                  << ' ' << processed_pairs << ' ' << maximum_columns << ' ' << peak_rss_kib()
                  << ' ' << geometric.size() << ' ' << geom_updates << ' ' << geom_rows
                  << ' ' << geom_pairs << ' ' << geom_columns << ' ' << frobenius_products
                  << ' ' << frobenius_term_products;
        if (projected) {
            std::cout << ' ' << used_projection << ' ' << projection.quotient_dimension
                      << ' ' << projection.relation_degree << ' ' << projection.cut_degree
                      << ' ' << projection.matrix_updates;
        }
        std::cout << '\n';
        for (const Polynomial &poly : output) {
            std::cout << poly.size();
            for (const auto &term : poly) {
                std::cout << ' ' << term.coefficient;
                for (int k = 0; k < variable_count; ++k)
                    std::cout << ' ' << ((term.monomial >> (7*k)) & 127);
            }
            std::cout << '\n';
        }
    } catch (const std::exception &error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
