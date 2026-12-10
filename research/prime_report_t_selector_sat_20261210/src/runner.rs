use crate::emitter::{blocking_assertion, emit_incremental_base, Backend, Rewrite};
use crate::ir::{homogeneous_matches, truth_pairs, ReportTSpec};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};
use std::io::{BufRead, BufReader, Read, Write};
use std::path::Path;
use std::process::{Command, Stdio};
use std::thread;

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub struct EnumerationResult {
    pub schema: String,
    pub spec_id: String,
    pub backend: Backend,
    pub formula_sha256: String,
    pub models: Vec<(usize, usize)>,
    pub truth_pairs: usize,
    pub final_status: String,
    pub complete_exact_output: bool,
    pub solver_stderr: String,
    pub solver_stderr_sha256: String,
    pub candidate_pair_enumerations: u64,
    pub pcc: String,
}

pub fn enumerate_models(
    spec: &ReportTSpec,
    rewrite: Rewrite,
    cvc5: &Path,
) -> Result<EnumerationResult, String> {
    spec.validate()?;
    let emitted = emit_incremental_base(spec, rewrite)?;
    let mut command = Command::new(cvc5);
    command
        .arg("--lang=smt2")
        .arg("--incremental")
        .arg("--stats")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    match rewrite.backend {
        Backend::QfffGb => {
            command.arg("--ff-solver=gb");
        }
        Backend::QfffSplit => {
            command.arg("--ff-solver=split");
        }
        Backend::QfbvMersenneCadical => {
            command.arg("--bv-solver=bitblast");
        }
    }
    let mut child = command
        .spawn()
        .map_err(|error| format!("spawn {}: {error}", cvc5.display()))?;
    let stderr = child.stderr.take().ok_or("cvc5 stderr pipe missing")?;
    let stderr_reader = thread::spawn(move || {
        let mut bytes = Vec::new();
        let mut reader = BufReader::new(stderr);
        reader.read_to_end(&mut bytes).map(|_| bytes)
    });
    let mut stdin = child.stdin.take().ok_or("cvc5 stdin pipe missing")?;
    let stdout = child.stdout.take().ok_or("cvc5 stdout pipe missing")?;
    let mut stdout = BufReader::new(stdout);
    writeln!(stdin, "{}", emitted.text).map_err(|error| error.to_string())?;
    stdin.flush().map_err(|error| error.to_string())?;

    let mut models = BTreeSet::new();
    let maximum_models = spec
        .left
        .len()
        .checked_mul(spec.right.len())
        .and_then(|value| value.checked_add(1))
        .ok_or("model bound overflow")?;
    let final_status = loop {
        writeln!(stdin, "(check-sat)").map_err(|error| error.to_string())?;
        stdin.flush().map_err(|error| error.to_string())?;
        let status = read_nonempty_line(&mut stdout)?;
        match status.as_str() {
            "sat" => {
                writeln!(stdin, "(get-value ({}))", emitted.model_names.join(" "))
                    .map_err(|error| error.to_string())?;
                stdin.flush().map_err(|error| error.to_string())?;
                let model_text = read_sexpression(&mut stdout)?;
                let (left, right) =
                    parse_indices(&model_text, spec.left_index_bits(), spec.right_index_bits())?;
                if left >= spec.left.len() || right >= spec.right.len() {
                    return Err(format!(
                        "solver returned out-of-range model ({left},{right})"
                    ));
                }
                if !homogeneous_matches(
                    &spec.curve,
                    spec.dickson_degree,
                    spec.left[left].point,
                    spec.right[right].point,
                ) {
                    return Err(format!("solver returned false model ({left},{right})"));
                }
                if !models.insert((left, right)) {
                    return Err(format!("solver repeated blocked model ({left},{right})"));
                }
                if models.len() >= maximum_models {
                    return Err("solver exceeded the complete assignment bound".into());
                }
                writeln!(stdin, "{}", blocking_assertion(spec, left, right)?)
                    .map_err(|error| error.to_string())?;
                stdin.flush().map_err(|error| error.to_string())?;
            }
            "unsat" | "unknown" => break status,
            other => return Err(format!("unexpected cvc5 status line {other:?}")),
        }
    };
    writeln!(stdin, "(exit)").map_err(|error| error.to_string())?;
    drop(stdin);
    let exit = child
        .wait()
        .map_err(|error| format!("wait for cvc5: {error}"))?;
    let stderr_bytes = stderr_reader
        .join()
        .map_err(|_| "cvc5 stderr reader panicked")?
        .map_err(|error| format!("read cvc5 stderr: {error}"))?;
    if !exit.success() {
        return Err(format!(
            "cvc5 exited {exit}; stderr: {}",
            String::from_utf8_lossy(&stderr_bytes)
        ));
    }
    let truth = truth_pairs(spec)?;
    let model_vector = models.into_iter().collect::<Vec<_>>();
    let complete_exact_output = final_status == "unsat" && model_vector == truth;
    let solver_stderr = String::from_utf8(stderr_bytes)
        .map_err(|error| format!("cvc5 stderr is not UTF-8: {error}"))?;
    let solver_stderr_sha256 = format!("{:x}", Sha256::digest(solver_stderr.as_bytes()));
    Ok(EnumerationResult {
        schema: "prime.report-t-selector-enumeration/v1".into(),
        spec_id: spec.id.clone(),
        backend: rewrite.backend,
        formula_sha256: emitted.statistics.formula_sha256,
        models: model_vector,
        truth_pairs: truth.len(),
        final_status,
        complete_exact_output,
        solver_stderr,
        solver_stderr_sha256,
        candidate_pair_enumerations: 0,
        pcc: "unverified".into(),
    })
}

fn read_nonempty_line(reader: &mut impl BufRead) -> Result<String, String> {
    loop {
        let mut line = String::new();
        let bytes = reader
            .read_line(&mut line)
            .map_err(|error| format!("read cvc5 stdout: {error}"))?;
        if bytes == 0 {
            return Err("unexpected EOF from cvc5".into());
        }
        let line = line.trim();
        if !line.is_empty() {
            return Ok(line.to_owned());
        }
    }
}

fn read_sexpression(reader: &mut impl BufRead) -> Result<String, String> {
    let mut result = String::new();
    let mut balance = 0_i64;
    let mut started = false;
    loop {
        let line = read_nonempty_line(reader)?;
        for byte in line.bytes() {
            match byte {
                b'(' => {
                    balance += 1;
                    started = true;
                }
                b')' => balance -= 1,
                _ => {}
            }
            if balance < 0 {
                return Err("malformed cvc5 S-expression".into());
            }
        }
        if !result.is_empty() {
            result.push(' ');
        }
        result.push_str(&line);
        if started && balance == 0 {
            return Ok(result);
        }
    }
}

fn parse_indices(
    text: &str,
    left_bits: usize,
    right_bits: usize,
) -> Result<(usize, usize), String> {
    let flattened = text.replace(['(', ')'], " ");
    let tokens = flattened.split_whitespace().collect::<Vec<_>>();
    if tokens.len() % 2 != 0 {
        return Err(format!("malformed Boolean model {text:?}"));
    }
    let values = tokens
        .as_chunks::<2>()
        .0
        .iter()
        .map(|pair| {
            let value = match pair[1] {
                "true" => true,
                "false" => false,
                other => return Err(format!("non-Boolean model value {other:?}")),
            };
            Ok((pair[0].to_owned(), value))
        })
        .collect::<Result<BTreeMap<_, _>, String>>()?;
    let decode = |prefix: &str, bits: usize| -> Result<usize, String> {
        let mut value = 0;
        for bit in 0..bits {
            let name = format!("{prefix}{bit}");
            if *values
                .get(&name)
                .ok_or_else(|| format!("model omits {name}"))?
            {
                value |= 1 << bit;
            }
        }
        Ok(value)
    };
    if values.len() != left_bits + right_bits {
        return Err("model contains an unexpected symbol".into());
    }
    Ok((decode("li", left_bits)?, decode("ri", right_bits)?))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn boolean_model_parser_is_total_on_expected_shape() {
        assert_eq!(
            parse_indices("((li0 true) (li1 false) (ri0 false) (ri1 true))", 2, 2).unwrap(),
            (1, 2)
        );
        assert!(parse_indices("((li0 maybe))", 1, 0).is_err());
        assert!(parse_indices("((li0 true) (extra false))", 1, 0).is_err());
    }
}
