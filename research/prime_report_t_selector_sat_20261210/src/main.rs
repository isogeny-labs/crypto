use prime_report_t_selector_sat::{
    emit_query, load_f8191_seed0_fixture, ArithmeticStyle, Backend, MuxStyle, Rewrite,
};
use serde_json::json;
use std::path::Path;

fn main() -> Result<(), String> {
    let mut arguments = std::env::args().skip(1);
    let command = arguments
        .next()
        .ok_or("usage: emit <census.gz> <size> <arm>")?;
    if command != "emit" {
        return Err(format!("unknown command {command:?}"));
    }
    let path = arguments.next().ok_or("missing census path")?;
    let size = arguments
        .next()
        .ok_or("missing prefix size")?
        .parse::<usize>()
        .map_err(|error| format!("invalid prefix size: {error}"))?;
    let arm = arguments.next().ok_or("missing arm")?;
    if arguments.next().is_some() {
        return Err("unexpected trailing argument".into());
    }
    let backend = match arm.as_str() {
        "qfff-gb" => Backend::QfffGb,
        "qfff-split" => Backend::QfffSplit,
        "qfbv-mersenne-cadical" => Backend::QfbvMersenneCadical,
        _ => return Err(format!("unknown arm {arm:?}")),
    };
    let mut spec = load_f8191_seed0_fixture(Path::new(&path))?;
    if ![4, 8, 12, 16, 24].contains(&size) {
        return Err("size is outside the frozen ladder".into());
    }
    spec.left.truncate(size);
    spec.right.truncate(size);
    let query = emit_query(
        &spec,
        Rewrite {
            mux: MuxStyle::Balanced,
            arithmetic: ArithmeticStyle::Ssa,
            share_dickson_denominator_square: true,
            backend,
        },
        &[],
    )?;
    eprintln!(
        "{}",
        serde_json::to_string(&json!({
            "schema": "prime.report-t-selector-emission/v1",
            "spec_id": spec.id,
            "size": size,
            "arm": arm,
            "statistics": query.statistics,
            "pcc": "unverified"
        }))
        .map_err(|error| error.to_string())?
    );
    print!("{}", query.text);
    Ok(())
}
