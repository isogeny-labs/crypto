use std::env;
use std::path::PathBuf;
use target_dependent_implicit_base::{
    execute_panel, freeze_json, panel_json, panel_pdf, panel_svg, seed_manifest_json, write_new,
};

fn usage() -> &'static str {
    "target-dependent-implicit-base\n\
     \n\
     USAGE:\n\
       target-dependent-implicit-base seeds --out seed-manifest.json\n\
       target-dependent-implicit-base freeze --root . --out FREEZE.v5.json\n\
       target-dependent-implicit-base run --root . --freeze FREEZE.v5.json --out runs/panel-v5\n\
     \n\
     seeds and freeze refuse overwrite. run verifies every frozen source hash\n\
     before any solver call and refuses to overwrite earlier evidence."
}

fn value_after(args: &[String], flag: &str) -> Result<String, String> {
    let index = args
        .iter()
        .position(|arg| arg == flag)
        .ok_or_else(|| format!("missing {flag}"))?;
    args.get(index + 1)
        .cloned()
        .ok_or_else(|| format!("missing value after {flag}"))
}

fn run() -> Result<String, String> {
    let args: Vec<String> = env::args().skip(1).collect();
    let Some(command) = args.first() else {
        return Err(usage().into());
    };
    match command.as_str() {
        "seeds" => {
            let out = PathBuf::from(value_after(&args, "--out")?);
            write_new(&out, seed_manifest_json().as_bytes())?;
            Ok(format!("wrote {}", out.display()))
        }
        "freeze" => {
            let root = PathBuf::from(value_after(&args, "--root")?);
            let out = args
                .iter()
                .position(|arg| arg == "--out")
                .map(|_| value_after(&args, "--out"))
                .transpose()?
                .unwrap_or_else(|| "FREEZE.json".into());
            let out = root.join(out);
            let json = freeze_json(&root)?;
            write_new(&out, json.as_bytes())?;
            Ok(format!("wrote {}", out.display()))
        }
        "run" => {
            let root = PathBuf::from(value_after(&args, "--root")?);
            let freeze = PathBuf::from(value_after(&args, "--freeze")?);
            let freeze = if freeze.is_absolute() {
                freeze
            } else {
                root.join(freeze)
            };
            let out = PathBuf::from(value_after(&args, "--out")?);
            let out = if out.is_absolute() {
                out
            } else {
                root.join(out)
            };
            let panel = execute_panel(&root, &freeze)?;
            write_new(&out.join("results.json"), panel_json(&panel).as_bytes())?;
            write_new(&out.join("RESULTS.svg"), panel_svg(&panel).as_bytes())?;
            write_new(&out.join("RESULTS.pdf"), &panel_pdf(&panel))?;
            let mut summary = format!(
                "candidate_kill={} distinct_candidate_bases={}",
                panel.candidate_kill.as_deref().unwrap_or("none"),
                panel.distinct_candidate_bases
            );
            for arm in &panel.summaries {
                summary.push_str(&format!(
                    " {}={}/106 ratio_w0={}",
                    arm.arm, arm.recovered, arm.ratio_to_rho[0]
                ));
            }
            Ok(summary)
        }
        "--help" | "-h" | "help" => Ok(usage().into()),
        other => Err(format!("unknown command {other}\n{}", usage())),
    }
}

fn main() {
    match run() {
        Ok(message) => println!("{message}"),
        Err(error) => {
            eprintln!("target-dependent-implicit-base error: {error}");
            std::process::exit(1);
        }
    }
}
