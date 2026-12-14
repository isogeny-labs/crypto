use super::{num, read, u};
use std::fs;

pub fn checks() {
    let panel = read("ic_binary_ksum_selection_20261201/results.json");
    let mut count = 0;
    for curve in panel["curves"].as_object().unwrap().values() {
        let costs = &curve["band_S"];
        for (i, dist) in curve["distance"].as_array().unwrap().iter().enumerate() {
            let best = |tag: &str| {
                let values: Vec<_> = costs
                    .as_object()
                    .unwrap()
                    .iter()
                    .filter(|(name, _)| name.contains(tag) && !name.ends_with("-aa"))
                    .map(|(_, v)| num(&v[i]))
                    .collect();
                assert_eq!(values.len(), 8);
                values.into_iter().fold(f64::INFINITY, f64::min)
            };
            let v = best("-psr-");
            for (key, den) in [
                ("psr_over_incumbent_pooled", best("-p-")),
                ("dist_psr_band", num(&costs["rho-neg"][i])),
                ("dist_psr_laneB_rho", num(&curve["rho_S_lane_B_reading"][i])),
            ] {
                assert!((v / den - num(&dist[key])).abs() < 1e-8);
            }
            count += 1;
        }
    }
    assert_eq!(count, 9);
    let transfer = read("negation_remeasure_20261113/remeasure.json");
    for band in ["neg_band", "best_band"] {
        let mut above = 0;
        let mut unresolved = 0;
        for target in transfer["targets"].as_object().unwrap().values() {
            for row in target["rows"].as_array().unwrap() {
                for arm in row["arms"].as_object().unwrap().values() {
                    let ratios = arm[format!("ratio_{band}")].as_array().unwrap();
                    assert_eq!(ratios.len(), 3);
                    if ratios.iter().all(|x| num(x) > 1.) {
                        above += 1;
                    } else {
                        assert_eq!(arm["lower_bound"], true);
                        unresolved += 1;
                    }
                }
            }
        }
        assert_eq!(above + unresolved, 162);
        println!("{band} above {above}, unresolved {unresolved}");
    }
    decomposition();
}

fn decomposition() {
    let path = "pdp_cold_unit_resolution_20261213/records";
    let mut counts = [0; 2];
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("..")
        .join(path);
    for entry in fs::read_dir(dir).unwrap() {
        let name = entry.unwrap().file_name().into_string().unwrap();
        if !name.starts_with("cell_") || !name.ends_with(".json") {
            continue;
        }
        let data = read(&format!("{path}/{name}"));
        assert_eq!(data["cells"].as_array().unwrap().len(), 1);
        let c = &data["cells"][0];
        for key in [
            "identity_ok",
            "invariance_ok",
            "parity_ok",
            "all_witnesses_verified",
        ] {
            assert_eq!(c[key], true);
        }
        let rows = c["per_target"].as_array().unwrap();
        assert_eq!(rows.len(), 50);
        if c["label"] == "aa" {
            assert!(name.ends_with("_aa.json"));
            let primary = read(&format!(
                "{path}/{}",
                name.replace("_aa.json", "_primary.json")
            ));
            assert_eq!(c["per_target"], primary["cells"][0]["per_target"]);
            counts[0] += 1;
            continue;
        }
        counts[1] += 1;
        for counter in ["adds", "pc", "glc"] {
            let mut shared = Vec::new();
            for (i, setup, probe) in [
                (1, "split_construction_adds", "split_left"),
                (3, "left_half_construction_adds", "left_half"),
                (5, "", "box_set"),
                (7, "", ""),
            ] {
                let (base, key) = if counter == "pc" {
                    (&c["membership_build_pc"], probe)
                } else {
                    (c, setup)
                };
                let fixed = if key.is_empty() { 0 } else { u(&base[key]) };
                let mut queries: Vec<_> = rows.iter().map(|r| u(&r["arms"][i][counter])).collect();
                queries.sort_unstable();
                assert_eq!(
                    fixed + queries[25],
                    u(&c[format!("total_arm_{counter}")][i])
                );
                shared.push((fixed + queries.iter().sum::<u64>(), i));
            }
            // Hypothetical reuse of exactly one setup across the 50 archived requests.
            assert_eq!(shared.iter().min().unwrap().1, 1);
        }
    }
    assert_eq!(counts, [3, 7]);
}
