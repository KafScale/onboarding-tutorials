#!/usr/bin/env bash
set -euo pipefail

example_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

printf "Stopping Flink standalone containers...\n"
cd "${example_dir}"
make down || true

printf "Done. Stop the KafScale quickstart with: docker compose down (in platform/deploy/docker-compose)\n"
