//! Curve25519 quotient isogenies `E -> E/<T2>` (degree 2) and
//! `E -> E/<T4>` (degree 4), computed and certified by
//! `src/bin/curve25519_quotients.rs`.
//!
//! The walk importer records the same degree-2 edges from the short
//! Weierstrass twin (slug suffix `36f15f4b`), because a walk root is a
//! short Weierstrass model.  The rows here are sourced at the registry
//! Montgomery-model Curve25519 curve (slug suffix `5eb6d947`) — the curve
//! the catalogue query resolves "Curve25519" to — and carry the degree-4
//! record, which the walk format cannot express (its importer sets
//! `ell = degree`).  Targets are the canonical-model curves the walk
//! importer inserts from the ell = 2 routes file; this importer runs
//! after it and reports a problem when an endpoint is missing.

use super::{bulk, s, Ctx, Report};
use anyhow::Result;
use serde_json::{json, Value};

pub const FILE: &str = "research/curve25519_quotients_20261212/curve25519_quotients.json";

const SQL: &str = "
INSERT INTO ec.isogeny (external_id, source_av_id, target_av_id, source_curve_id, target_curve_id, dimension, degree, ell,
       kernel_structure, is_separable, field_of_definition_id, formula, kernel_polynomial, kernel_generators, codomain_raw, post_isomorphism,
       direction, certificate, status, provenance_id)
SELECT r.id, sa.id, ta.id, sc.id, tc.id, 1, r.degree, r.ell, r.kernel_structure, true, sc.field_id,
       r.formula::ec.isogeny_formula, r.kernel_polynomial, r.kernel_generators, r.codomain, r.post_isomorphism,
       r.direction::ec.volcano_direction, r.certificate, r.status::ec.fact_status, $2::bigint
FROM jsonb_to_recordset($1::jsonb) AS r(id text, source_slug text, target_slug text, degree numeric, ell numeric,
     kernel_structure numeric[], kernel_polynomial jsonb, kernel_generators jsonb, codomain jsonb,
     post_isomorphism jsonb, direction text, certificate text, status text, formula text)
JOIN ec.curve sc ON sc.icv1_slug = r.source_slug
JOIN ec.curve tc ON tc.icv1_slug = r.target_slug
JOIN ec.abelian_variety sa ON sa.curve_id = sc.id
JOIN ec.abelian_variety ta ON ta.curve_id = tc.id
ON CONFLICT DO NOTHING";

/// The rows this importer builds from the dataset document.
fn rows(doc: &Value) -> Vec<Value> {
    let mut out = Vec::new();
    for iso in doc["isogenies"].as_array().into_iter().flatten() {
        out.push(json!({
            "id": iso["external_id"],
            "source_slug": iso["source_slug_montgomery"],
            "target_slug": iso["target_slug_canonical"],
            "degree": iso["degree"],
            "ell": iso["ell"],
            "kernel_structure": iso["kernel_structure"],
            "kernel_polynomial": iso["kernel_polynomial"],
            "kernel_generators": iso["kernel_generators"],
            "codomain": iso["codomain_raw"],
            "post_isomorphism": iso["post_isomorphism"],
            "direction": iso["direction"],
            "certificate": iso["certificate"],
            "status": iso["status"],
            "formula": iso["formula"],
        }));
    }
    out
}

pub async fn import(ctx: &Ctx<'_>) -> Result<Report> {
    let input = ctx.read(FILE)?;
    let mut report = Report::new(&input);
    let src = ctx
        .source(&input.rel_path, &input.sha256, "Curve25519 quotient isogenies (src/bin/curve25519_quotients.rs)")
        .await?;
    let prov =
        ctx.provenance(src, "curve25519_quotients Velu deg2/deg4 with dual and composition certificates", None).await?;
    let built = rows(&input.doc);
    let expected = built.len() as u64;
    let written = bulk(ctx.client, SQL, &built, prov).await?;
    report.count("isogenies", written);
    if written != expected {
        report.problem(format!(
            "cofactor quotient rows: wrote {written} of {expected} (source or canonical target curve missing; run registry and walks first)"
        ));
    }
    // The dataset must carry exactly the deg2 and deg4 records.
    let degs: Vec<String> = built.iter().filter_map(|r| s(&r["degree"]).map(|d| d.to_string())).collect();
    if degs != ["2".to_string(), "4".to_string()] {
        report.problem(format!("cofactor quotient degrees are {degs:?}, expected [2, 4]"));
    }
    Ok(report)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dataset_carries_deg2_and_deg4() {
        let doc: Value = serde_json::from_str(include_str!(
            "../../../research/curve25519_quotients_20261212/curve25519_quotients.json"
        ))
        .expect("dataset parses");
        assert_eq!(doc["schema"], "ecdb.cofactor-quotients/v1");
        let built = rows(&doc);
        assert_eq!(built.len(), 2);
        assert_eq!(built[0]["degree"], 2);
        assert_eq!(built[1]["degree"], 4);
        assert_eq!(built[0]["ell"], 2);
        assert_eq!(built[1]["ell"], 2);
        assert_eq!(built[1]["kernel_structure"], json!([4]));
        assert_eq!(built[0]["status"], "proved");
        assert_eq!(built[1]["status"], "proved");
        let ids: Vec<&str> = built.iter().filter_map(|r| r["id"].as_str()).collect();
        assert_eq!(ids.len(), 2);
        assert_ne!(ids[0], ids[1]);
        for r in &built {
            assert!(r["source_slug"].as_str().unwrap().ends_with("5eb6d947"));
            assert!(!r["target_slug"].as_str().unwrap().is_empty());
            assert_eq!(r["kernel_polynomial"].as_array().unwrap().len(), if r["degree"] == 2 { 2 } else { 3 });
        }
    }
}
