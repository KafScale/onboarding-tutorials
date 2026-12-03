#!/usr/bin/env bash
set -euo pipefail

example_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
submit_target="${SUBMIT_TARGET:-submit-local}"
build_jar="${BUILD_JAR:-0}"
host_broker="${KAFSCALE_HOST_BOOTSTRAP_SERVERS:-127.0.0.1:9093}"
flink_net="${FLINK_NET:-docker-compose_kafscale}"

if ! docker network inspect "${flink_net}" >/dev/null 2>&1; then
  echo "Docker network ${flink_net} not found." >&2
  echo "Start the Compose quickstart first: https://kafscale.io/local-quickstart/" >&2
  echo "If your Compose project has another name, set FLINK_NET to <project>_kafscale." >&2
  exit 1
fi

if [[ "${SKIP_SEED:-0}" != "1" ]]; then
  if ! command -v kcat >/dev/null 2>&1; then
    echo "kcat is required for seeding messages. Install it or set SKIP_SEED=1." >&2
    exit 1
  fi
  printf "Seeding demo-topic-1 through %s...\n" "${host_broker}"
  printf "message-1\nmessage-2\nmessage-3\nmessage-4\nmessage-5\n" | kcat -b "${host_broker}" -t demo-topic-1 -P
  kcat -b "${host_broker}" -t demo-topic-1 -C -o -5 -e
else
  echo "SKIP_SEED=1 set: skipping kcat seeding."
fi

printf "Starting Flink standalone (Docker) and submitting job...\n"
cd "${example_dir}"
make up FLINK_NET="${flink_net}"
make status FLINK_NET="${flink_net}"
make "${submit_target}" FLINK_NET="${flink_net}" BUILD_JAR="${build_jar}" KAFSCALE_SETUP_PROFILE="${KAFSCALE_SETUP_PROFILE:-default}" KAFSCALE_STARTING_OFFSETS="${KAFSCALE_STARTING_OFFSETS:-earliest}"
