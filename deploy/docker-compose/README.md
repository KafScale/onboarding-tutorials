<!--
Copyright 2026 Alexander Alten (novatechflow), NovaTechflow (novatechflow.com).
This project is supported and financed by Scalytics, Inc. (www.scalytics.io).

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
-->

# KafScale Docker Compose

Pinned reference of the [local quickstart](https://kafscale.io/local-quickstart/) Compose stack at v2.2.0, copied here so the tutorials can be used without a platform checkout. The developer guide starts the stack from a KafScale/platform checkout.

## Prerequisites

1. Docker with Compose v2.20 or later
2. Internet access to pull `ghcr.io/kafscale/*:v2.2.0` and to build MinIO

MinIO is not published as a ready-made image by KafScale or upstream, so Compose builds it from source on first use (`test/e2e/minio.Dockerfile` at the `v2.2.0` tag of KafScale/platform). The first start can take several minutes. Its credentials and volumes are for local testing only.

## Quick Start

```bash
cd deploy/docker-compose
docker compose up -d --wait
curl -fsS http://127.0.0.1:9094/readyz
docker compose down
```

`REGISTRY` and `TAG` select another registry or published release. The defaults are `ghcr.io` and `v2.2.0`.

## Services

| Service | Host address | Description |
|---------|--------------|-------------|
| **etcd** | 127.0.0.1:2379 | Coordination store |
| **minio** | 127.0.0.1:9000, 9001 | S3 storage (API, Console) |
| **broker** | 127.0.0.1:9092 | KafScale broker (advertises `broker:9092` inside the Compose network) |
| **proxy** | 127.0.0.1:9093, 8080, 9094 | Kafka endpoint for host clients, LFS HTTP API, health |
| **console** | 127.0.0.1:3080 | Web console at `/ui/` (user `kafscaleadmin`, password `kafscale`) |
| **e72-browser-demo** | 127.0.0.1:3072 | Browser LFS demo, enabled with `--profile demo` |

Host ports bind to the IPv4 loopback address only. Use `127.0.0.1` rather than `localhost`.

## Connect a Client

Host clients use the proxy:

```bash
printf 'hello\n' | kcat -P -b 127.0.0.1:9093 -t test-topic
kcat -C -b 127.0.0.1:9093 -t test-topic -o beginning -e
```

Containers on the Compose network use `broker:9092`. The proxy advertises `127.0.0.1:9093`, which only host processes can reach.

## LFS

LFS is a feature of the unified proxy (`KAFSCALE_PROXY_LFS_ENABLED=true`). The standalone `kafscale-lfs-proxy` image no longer exists.

```bash
curl -X POST http://127.0.0.1:8080/lfs/produce \
  -H "X-Kafka-Topic: test-uploads" \
  -H "Content-Type: application/octet-stream" \
  --data-binary @myfile.bin

curl -X POST http://127.0.0.1:8080/lfs/download \
  -H "Content-Type: application/json" \
  -d '{"bucket":"kafscale","key":"default/test-uploads/lfs/...","mode":"presign"}'
```

## Troubleshooting

```bash
docker compose ps
docker compose logs --tail=100 broker proxy
```

`docker compose down` keeps the data volumes. `docker compose down -v` also deletes the stored data.
