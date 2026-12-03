#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
status=0

fail() {
  echo "FAIL: $*" >&2
  status=1
}

while IFS= read -r file; do
  if ! head -n 1 "$file" | grep -q '^#!'; then
    fail "$file has no shebang line"
  fi
  mode="$(git ls-files -s -- "$file" | cut -c1-6)"
  if [[ "$mode" != "100755" ]]; then
    fail "$file is not executable (git mode $mode)"
  fi
  if ! bash -n "$file"; then
    fail "$file does not parse with bash -n"
  fi
done < <(git ls-files '*.sh')

paths=(tutorial deploy scripts)
if [[ -d examples ]]; then
  paths+=(examples)
fi

stale='/Users/|ghcr\.io/novatechflow|192\.168\.0\.131|demo-guide-pf|:39092'
if git grep -nIE "$stale" -- "${paths[@]}" ':!tutorial/publication-drafts' ':!deploy/docker-compose/README.md'; then
  fail "stale paths, images or ports found"
fi

if git grep -nIE 'kafscale\.io/v1alpha1' -- "${paths[@]}" ':!tutorial/publication-drafts'; then
  fail "deprecated API version kafscale.io/v1alpha1 found"
fi

if git grep -nIE 'examples/(agents|E[0-9]|tasks)|(^|[[:space:]])cd examples/' -- tutorial/Makefile scripts deploy tutorial/*/README.md tutorial/101_kafscale-dev-guide; then
  fail "stale examples/ path found"
fi

for dir in tutorial/101_kafscale-dev-guide tutorial/E10_java-kafka-client-demo tutorial/E20_spring-boot-kafscale-demo tutorial/E30_flink-kafscale-demo tutorial/E40_spark-kafscale-demo tutorial/E50_JS-kafscale-demo; do
  if git grep -nIE 'make demo( |$)|\.\./\.\./(docs|examples)/|cd examples/' -- "$dir" ':!tutorial/E50_JS-kafscale-demo/Makefile'; then
    fail "$dir points at the removed platform examples layout"
  fi
done

compat="tutorial/E50_JS-kafscale-demo/KAFSCALE-COMPATIBILITY.md"
if ! git grep -q -- '--replication-factor' -- "$compat"; then
  fail "$compat has no --replication-factor create example"
fi
if ! git grep -qE 'kafka-topics(\.sh)?[[:space:]].*--create|--create' -- "$compat"; then
  fail "$compat has no kafka-topics --create example"
fi
if ! git grep -q 'CreateTopics v0 to v7' -- "$compat"; then
  fail "$compat must describe CreateTopics v0 to v7"
fi
if git grep -q 'CreateTopics v0 to v2' -- "$compat"; then
  fail "$compat still describes CreateTopics v0 to v2"
fi

python3 - <<'PY' || status=1
import glob
import sys
import yaml

bad = 0
for path in sorted(glob.glob("deploy/demo/*.yaml")):
    with open(path) as handle:
        try:
            list(yaml.safe_load_all(handle))
        except yaml.YAMLError as exc:
            print(f"FAIL: {path}: {exc}", file=sys.stderr)
            bad = 1
sys.exit(bad)
PY

exit "$status"
