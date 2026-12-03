<!--
Copyright 2025 Alexander Alten (novatechflow), NovaTechflow (novatechflow.com).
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

# Flink Word Count Demo (E30)

This section adds a Flink-based word count job that consumes from KafScale and keeps separate counts for headers, keys, and values. It also tracks `no-key`, `no-header`, and `no-value` stats.

**What you'll learn**:
- How Apache Flink consumes from KafScale using the Kafka connector
- Stateful stream processing with keyed state for word counts
- Deploying Flink jobs in standalone, Docker, and Kubernetes modes
- Handling common Flink-Kafka integration issues (idempotence, offset commits)

**After this exercise, you'll be able to**:
- Build and deploy a Flink streaming job that reads from KafScale
- Configure Flink's Kafka connector with nontransactional settings (`at-least-once` or `none`; idempotence is supported)
- Manage stateful computations (word counts) using Flink's keyed state
- Troubleshoot transaction-related errors when integrating Flink with KafScale
- Choose between standalone, Docker, and Kubernetes deployment modes for Flink jobs

> **Prerequisites**:
> - JDK 17+ and Maven 3.6+
> - `kcat` to send test messages
> - KafScale running from the Compose quickstart (from [Chapter 2](02-quick-start.md) or restart now)

**Estimated time**: 20-30 minutes (includes building Flink job and verifying output)

## Step 1: Start KafScale

Start the Compose stack if it is not running:

```bash
cd platform/deploy/docker-compose
docker compose up -d --wait
```

## Step 2: Run the Flink job

### Option A: Standalone (no Docker)

Run the job directly from the `onboarding-tutorials` checkout:

```bash
cd tutorial/E30_flink-kafscale-demo
make run-jar-standalone
```

In another terminal, send some words:

```bash
echo "hello kafscale hello flink" | kcat -P -b 127.0.0.1:9093 -t demo-topic-1
```

Or use the helper script (seeds five messages, then runs the job):

```bash
./scripts/run-standalone-local.sh
```

The local Web UI is available at `http://localhost:8091` by default.

### Option B: Flink standalone in Docker

The Flink containers join the Compose network and read from the broker service `broker:9092`, because the quickstart proxy advertises `127.0.0.1:9093`, which only host processes can reach. The network is named `<compose project>_kafscale` (`docker-compose_kafscale` by default). Set `FLINK_NET` if yours differs.

Build the jar and submit via Docker Flink:

```bash
cd tutorial/E30_flink-kafscale-demo
make up
make status
make submit-local
```

The Flink Web UI is at `http://localhost:8081`. Stop the containers with `make down`.

### One-command local flow (Docker)

```bash
./scripts/run-docker-local.sh
```

Set `SKIP_SEED=1` to skip seeding sample messages.
Set `BUILD_JAR=1` to rebuild the jar layer when needed.

By default the job listens on `demo-topic-1`.

## Step 3: Run inside a Kubernetes cluster

Install the KafScale operator first with the Helm steps in the [Kubernetes quickstart](https://kafscale.io/quickstart/). The manifests in `deploy/demo` create a self-contained cluster named `kafscale` in the namespace `kafscale-demo`. The image is built locally and is not published.

Build and load the MinIO image once (upstream MinIO images are no longer pullable) and the Flink image, from the repository root:

```bash
docker build -f test/e2e/minio.Dockerfile -t kafscale-minio:local https://github.com/KafScale/platform.git#v2.2.0
kind load docker-image kafscale-minio:local --name '<your kind cluster>'
docker build -t kafscale-flink-demo:dev tutorial/E30_flink-kafscale-demo
kind load docker-image kafscale-flink-demo:dev --name '<your kind cluster>'
```

Deploy the demo cluster and the job:

```bash
kubectl apply -f deploy/demo/namespace.yaml
kubectl apply -f deploy/demo/s3-secret.yaml -f deploy/demo/minio.yaml
kubectl apply -f deploy/demo/kafscale-cluster.yaml -f deploy/demo/kafscale-topics.yaml
kubectl apply -f deploy/demo/flink-wordcount-app.yaml
```

Follow logs:

```bash
kubectl -n kafscale-demo logs deployment/flink-wordcount-app -f
```

Clean up:

```bash
kubectl -n kafscale-demo delete deployment flink-wordcount-app
```

### One-command k8s flow

```bash
./scripts/run-k8s-stack.sh
```

Skip the image build and reuse an existing image:

```bash
SKIP_BUILD=1 ./scripts/run-k8s-stack.sh
```

## Profiles and listener note

The Flink job uses the same three profiles as the Spring Boot app:

- `default`: Compose quickstart proxy on `127.0.0.1:9093`
- `cluster`: in-cluster broker at `kafscale-broker:9092`
- `local-lb`: local app + remote broker through a load balancer you provide at `localhost:59092`

Set the profile with `KAFSCALE_SETUP_PROFILE`, `KAFSCALE_PROFILE`, or `--profile=...`.

> **Note:** The stack exposes one address per network context: `127.0.0.1:9093` for host processes, `broker:9092` for containers on the Compose network.

## Output format

You will see running counts like:

```
header | authorization => 5
key | order => 12
value | widget => 9
stats | no-key => 3
```

## What You Should Know Now

After completing the Flink word count demo, verify you can:

- [ ] Build the Flink job with Maven
- [ ] Run the job in standalone mode (local Flink)
- [ ] Understand why Flink exactly-once transactions remain unsupported
- [ ] Troubleshoot transaction-related errors (see [Troubleshooting](05-troubleshooting.md))
- [ ] Interpret word count output from headers, keys, values, and stats
- [ ] Deploy the job in different modes (standalone, Docker, Kubernetes)

**Checkpoint**: If you see running word counts in the console, your Flink job is successfully processing KafScale data!

**Next**: Try the [Spark Word Count Demo (E40)](08-spark-wordcount-demo.md) for micro-batch processing, or return to [Next Steps](06-next-steps.md).
