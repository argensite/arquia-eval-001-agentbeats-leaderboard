#!/usr/bin/env bash
set -euo pipefail
repo="$PWD"
work="$(mktemp -d -p "$RUNNER_TEMP" agentbeats-XXXXXXXX)"
evidence="$RUNNER_TEMP/agentbeats-evidence"
scenario="$repo/scenario.json5"
if [[ "$ASSESSMENT_MODE" == internal-rehearsal ]]; then
  scenario="$repo/scenario-rehearsal.json5"
fi
docker pull "$AMBER_IMAGE"
cid="$(docker create "$AMBER_IMAGE")"
docker cp "$cid:/amber" "$work/amber"
docker rm "$cid" >/dev/null
chmod +x "$work/amber"
compose=(docker compose -f "$work/compose/compose.yaml" -p "arquia-amber-$GITHUB_RUN_ID")
proxy_pid=
cleanup() {
  status=$?
  if [[ -n "$proxy_pid" ]]; then
    kill "$proxy_pid" 2>/dev/null || true
    wait "$proxy_pid" 2>/dev/null || true
  fi
  if [[ "$status" -ne 0 && -f "$work/compose/compose.yaml" ]]; then
    "${compose[@]}" ps || true
    if [[ "$ASSESSMENT_MODE" == internal-rehearsal ]]; then
      "${compose[@]}" logs --tail 100 |
        grep -E 'Rejected assessment|Starting assessment|Assessment (failed|finished)|Timeout: agents not ready' |
        cut -c1-500 || true
    fi
    cat "$work/proxy.log" 2>/dev/null || true
  fi
  if [[ -f "$work/compose/compose.yaml" ]]; then "${compose[@]}" down -v || true; fi
}
trap cleanup EXIT

"$work/amber" compile "$scenario" --output "$work/scenario-ir.json" --docker-compose "$work/compose"
jq -e '.exports[] | select(.name == "results" and .capability.kind == "http")' "$work/scenario-ir.json" >/dev/null
"${compose[@]}" pull --quiet
"${compose[@]}" up -d
"$work/amber" proxy "$work/compose" --project-name "arquia-amber-$GITHUB_RUN_ID" \
    --export "results=127.0.0.1:18080" > "$work/proxy.log" 2>&1 &
proxy_pid=$!
deadline=$((SECONDS+300))
while (( SECONDS < deadline )); do
  kill -0 "$proxy_pid"
  if curl -fsS --max-time 4 http://127.0.0.1:18080/ -o "$work/results.json" 2>/dev/null; then
    state="$(jq -r '.status // empty' "$work/results.json")"
    [[ -z "$state" || "$state" == running ]] || break
  fi
  sleep 3
done
jq -e '.status == "completed" and (.results | type == "array") and (.results | length == 1)' "$work/results.json" >/dev/null
mkdir -p "$evidence/results" "$evidence/submissions"
key="${GITHUB_RUN_ID}-${GITHUB_RUN_ATTEMPT}"
participants="$(npx --yes json5@2.2.3 "$scenario" | jq -c '(.metadata.agentbeats_ids // {}) | {green,candidate}')"
jq --argjson participants "$participants" '. + {participants:$participants}' "$work/results.json" > "$evidence/results/$key.json"
cp "$scenario" "$evidence/submissions/$key.json5"
image_digests="$(jq -r '.components[] | select(.program) | [.moniker,.program.image] | @tsv' "$work/scenario-ir.json" | while IFS=$'\t' read -r name image; do
  printf '%s\t%s\n' "$name" "$(docker image inspect "$image" --format '{{index .RepoDigests 0}}')"
done | jq -Rn '[inputs | split("\t") | {(.[0]): .[1]}] | add // {}')"
manifest_digests="$(jq '[.components[] | {(.moniker): .digest}] | add // {}' "$work/scenario-ir.json")"
jq -n --argjson images "$image_digests" --argjson manifests "$manifest_digests" --arg utc "$(date -u +%FT%TZ)" \
  '{image_digests:$images,manifest_digests:$manifests,timestamp:$utc,
  github_actions:{repository_url:(env.GITHUB_SERVER_URL+"/"+env.GITHUB_REPOSITORY),
  workflow_ref:env.GITHUB_WORKFLOW_REF,workflow_sha:env.GITHUB_WORKFLOW_SHA,
  run_id:env.GITHUB_RUN_ID,run_attempt:env.GITHUB_RUN_ATTEMPT}}' > "$evidence/submissions/$key-provenance.json"
(cd "$evidence" && sha256sum "results/$key.json") > "$evidence/SHA256SUMS.txt"

if [[ "$ASSESSMENT_MODE" == internal-rehearsal ]]; then
  jq -e '.results[0] | .schema == "arquia.agentbeats/1" and .origin == "internal" and .mode == "reference-a2a"
    and .kit.revision == "772b352e9c7429c7ceb6227b7faaa73dae266044"
    and .run_state == "completed" and .kit_report.total == 34 and .kit_report.passed == 34' "$evidence/results/$key.json" >/dev/null
  python3 -m pip install --quiet --target "$work/py" 'duckdb==1.4.4'
  PYTHONPATH="$work/py" python3 - "$evidence/results/$key.json" "$repo/results.sql" <<'PY'
from pathlib import Path
import sys
import duckdb
report, query=map(Path,sys.argv[1:])
db=duckdb.connect(':memory:')
db.read_json(str(report)).create('results')
assert db.execute(query.read_text()).fetchall()==[]
print('DuckDB accepted the real envelope and excluded the internal reference from the public table.')
PY
  printf 'Official Amber gateway delivered the internal A2A receipt: 34/34.\n' >> "$GITHUB_STEP_SUMMARY"
else
  jq -e '.results[0] | .origin == "external-declared" and .mode == "external"' "$evidence/results/$key.json" >/dev/null
  printf 'The external evidence is ready for review. Publication is manual.\n' >> "$GITHUB_STEP_SUMMARY"
fi
