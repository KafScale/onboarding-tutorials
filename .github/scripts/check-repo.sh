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

stale='/Users/|ghcr\.io/novatechflow|192\.168\.0\.131|demo-guide-pf|:39092'
if git grep -nIE "$stale" -- tutorial deploy ':!tutorial/publication-drafts' ':!deploy/docker-compose/README.md'; then
  fail "stale paths, images or ports found"
fi

if git grep -nIE 'kafscale\.io/v1alpha1' -- deploy/demo; then
  fail "deploy/demo uses a deprecated API version"
fi

for dir in tutorial/101_kafscale-dev-guide tutorial/E10_java-kafka-client-demo tutorial/E20_spring-boot-kafscale-demo tutorial/E30_flink-kafscale-demo tutorial/E40_spark-kafscale-demo tutorial/E50_JS-kafscale-demo; do
  if git grep -nIE 'make demo( |$)|\.\./\.\./(docs|examples)/|cd examples/' -- "$dir" ':!tutorial/E50_JS-kafscale-demo/Makefile'; then
    fail "$dir points at the removed platform examples layout"
  fi
done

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
