#!/usr/bin/env bash
set -euo pipefail

example_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo_root="$(cd "${example_dir}/../.." && pwd)"
image="${FLINK_DEMO_IMAGE:-kafscale-flink-demo:dev}"
kind_cluster="${KAFSCALE_KIND_CLUSTER:-}"
skip_build="${SKIP_BUILD:-0}"
profile="${KAFSCALE_PROFILE:-cluster}"

if ! kubectl get crd kafscaleclusters.kafscale.io >/dev/null 2>&1; then
  echo "The KafScale operator is not installed in the current Kubernetes context." >&2
  echo "Install it first with the Helm steps in https://kafscale.io/quickstart/" >&2
  exit 1
fi

if [[ "${skip_build}" != "1" ]]; then
  printf "Building Flink demo image %s...\n" "${image}"
  docker build -t "${image}" "${example_dir}"
  if [[ -n "${kind_cluster}" ]]; then
    printf "Loading image into kind cluster %s...\n" "${kind_cluster}"
    kind load docker-image "${image}" --name "${kind_cluster}"
  fi
else
  printf "SKIP_BUILD=1 set: using existing image %s\n" "${image}"
fi

printf "Deploying the KafScale demo cluster and the Flink job...\n"
kubectl apply -f "${repo_root}/deploy/demo/namespace.yaml"
kubectl apply -f "${repo_root}/deploy/demo/s3-secret.yaml" -f "${repo_root}/deploy/demo/minio.yaml"
kubectl apply -f "${repo_root}/deploy/demo/kafscale-cluster.yaml" -f "${repo_root}/deploy/demo/kafscale-topics.yaml"
kubectl apply -f "${repo_root}/deploy/demo/flink-wordcount-app.yaml"
kubectl -n kafscale-demo set env deployment/flink-wordcount-app KAFSCALE_PROFILE="${profile}"

printf "Done. Use: kubectl -n kafscale-demo logs deployment/flink-wordcount-app -f\n"
