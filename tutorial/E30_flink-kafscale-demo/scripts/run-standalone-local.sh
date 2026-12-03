#!/usr/bin/env bash
set -euo pipefail

example_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "${SKIP_SEED:-0}" != "1" ]]; then
  if ! command -v kcat >/dev/null 2>&1; then
    echo "kcat is required for seeding messages. Install it or set SKIP_SEED=1." >&2
    exit 1
  fi
  broker="${KAFSCALE_BOOTSTRAP_SERVERS:-127.0.0.1:9093}"
  printf "Seeding demo-topic-1 through %s...\n" "${broker}"
  printf "message-1\nmessage-2\nmessage-3\nmessage-4\nmessage-5\n" | kcat -b "${broker}" -t demo-topic-1 -P
  kcat -b "${broker}" -t demo-topic-1 -C -o -5 -e
else
  echo "SKIP_SEED=1 set: skipping kcat seeding."
fi

export KAFSCALE_STARTING_OFFSETS="${KAFSCALE_STARTING_OFFSETS:-earliest}"
printf "Running the Flink job in a standalone JVM (Web UI at http://localhost:8091)...\n"
cd "${example_dir}"
make run-jar-standalone
