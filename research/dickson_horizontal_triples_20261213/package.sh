#!/usr/bin/env bash
# Serialize completed rows from either study. Never overwrites an existing export.
set -euo pipefail
export LC_ALL=C
case ${1:-} in historical|all_sizes) ;; *) exit 2;; esac
cd "$(dirname "$0")/$1"
[[ ! -e export.json && -s rows.csv ]] || exit 2
source_commit=$(git rev-parse HEAD)
case "$1" in
 historical)
   inputs=(../data/summary.csv ../data/summary2.csv ../SHA256SUMS ../FOLLOWUP.md ../coverage.cpp transcribe.awk)
   source_commit=$(jq -r .extensions.summary_tree protocol.json);;
 all_sizes)
   inputs=(support.cpp PROTOCOL.md seed-manifest.json host.txt verdict.txt build.txt)
   source_commit=$(git rev-parse HEAD);;
esac
file_entry(){
 jq -cn --arg path "$1" --arg kind "$2" --arg digest "$(sha256sum "$1"|cut -c1-64)" --argjson size "$(wc -c <"$1")" '{path:$path,kind:$kind,sha256:$digest,bytes:$size}'
}
script=$(jq -r .analysis_plan.script.path protocol.json)
files=$( { file_entry rows.csv raw; file_entry protocol.json protocol; for f in "${inputs[@]}"; do file_entry "$f" other; done; }|jq -s .)
jq -Rn --argjson files "$files" --argjson analysis "$(file_entry "$script" analysis)" \
  --arg created "$(date -u +%FT%TZ)" --arg sha "$source_commit" --slurpfile protocol protocol.json '
  $protocol[0] as $p | (input|split(",")) as $header |
  [inputs|split(",") as $fields |
   reduce range(0; $header|length) as $i ({}; .[$header[$i]]=$fields[$i]) |
   {run_id,arm,instance_id,replicate:(.replicate|tonumber),seed:(.seed//null),warmup:false,status:"succeeded",outcome_class:"completed",
    attempts:1,resumed:0,checkpoint:null,
    measurements:{counted:(del(.run_id,.arm,.instance_id,.replicate,.seed)|with_entries(select(.value!="")|.value|=tonumber)),
      wall_seconds:null,wall_valid:false,cpu_user_seconds:null,cpu_sys_seconds:null,max_rss_bytes:null,counters:{}},
    isolation:{tier:null,contended:null,blockers:[]},verification:{status:"not_run",verifier:null},
    exclusion:{excluded:false,rule:null},artifacts:[],started_at:null,finished_at:null,worker:null,backend_ref:null}
  ] as $runs | ($runs|length) as $n |
  {schema:"experiment.export/v1",export_id:($p.protocol_id+"-export"),created:$created,
   protocol:{path:"protocol.json",sha256:$p.freeze.protocol_sha256,protocol_id:$p.protocol_id,version:$p.version},
   producer:{runtime:"codex_cli",model:null,session:null,role:"executor"},
   source:{repo:"crypto",commit:$sha,dirty:null},backend:"manual",
   host:{path:null,sha256:null,class_id:null,summary:{cpu_model:null,logical_cpus:null,memory_bytes:null,kernel:null,hypervisor:null,isolation_tier_max:null}},
   arms:[$p.arms[]|{id,role,binary_sha256:null,commit:(.instrument.commit//$sha)}],
   runs:$runs,flow:{planned:$n,attempted:$n,completed:$n,not_completed:0,interrupted:0,resumed:0,excluded:[]},
   files:$files,analysis:{script:$analysis,blinded:false,blinding_key_sha256:null,outputs:[],unmasked_at:null},
   notes:[],reviews_dir:"reviews"}' <rows.csv >export.json
