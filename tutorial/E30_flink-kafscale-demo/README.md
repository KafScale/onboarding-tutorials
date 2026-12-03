# Flink KafScale Word Count Demo (E30)

A streaming word count application using Apache Flink 1.18 to process Kafka messages from KafScale. Counts words from message headers, keys, and values separately, tracking statistics for missing fields.

## Quick Start (Standalone Mode)

```bash
# 1. Start KafScale with Docker Compose (see https://kafscale.io/local-quickstart/)
git clone https://github.com/KafScale/platform.git
(cd platform/deploy/docker-compose && docker compose up -d --wait)

# 2. Run the Flink job locally (with Web UI at http://localhost:8091)
cd tutorial/E30_flink-kafscale-demo
make run-jar-standalone

# 3. In a second terminal, send some words
echo "hello kafscale hello flink" | kcat -P -b 127.0.0.1:9093 -t demo-topic-1
```

The job will:
- Consume from `demo-topic-1`
- Count words in headers, keys, and values
- Print running counts to console
- Expose Flink Web UI at [http://localhost:8091](http://localhost:8091)

## What This Demo Does

This example demonstrates:
- **Flink Kafka Source**: Consuming from KafScale using Flink's Kafka connector
- **Stateful stream processing**: Maintaining running word counts with keyed state
- **Multiple field parsing**: Extracting and counting words from headers, keys, and values
- **Kafka sink**: Writing aggregated counts back to Kafka (optional, enabled by default)
- **Deployment flexibility**: Run standalone, in Docker, or on Kubernetes

## Prerequisites

- JDK 17+ and Maven 3.6+ (the job compiles to Java 11 bytecode)
- Docker with Compose v2.20+ for the KafScale quickstart stack and for Docker mode
- `kcat` to send test messages
- For Kubernetes mode only: `kubectl`, `kind` and `helm`

## Deployment Modes

Choose your deployment mode based on your environment:

### Mode 1: Standalone Java (Recommended for Getting Started)

**Best for:** Local development and testing
**Flink Web UI:** [http://localhost:8091](http://localhost:8091)

**Manual steps** (KafScale already running from the Compose quickstart):
```bash
make run-jar-standalone
```

**One-command setup** (seeds five messages first, then runs the job):
```bash
./scripts/run-standalone-local.sh
```

**What it does:**
- Builds the job JAR
- Runs Flink in local mode with embedded Web UI
- Reads from the proxy at `127.0.0.1:9093`

### Mode 2: Docker Standalone Cluster

**Best for:** Testing Flink cluster behavior locally
**Flink Web UI:** [http://localhost:8081](http://localhost:8081)

The Flink containers join the Compose network and read from the broker service `broker:9092`. The quickstart proxy advertises `127.0.0.1:9093`, which only host processes can reach. The network is named `<compose project>_kafscale`; the default is `docker-compose_kafscale`, and `FLINK_NET` overrides it.

**One-command setup:**
```bash
./scripts/run-docker-local.sh
```

**Manual steps:**
```bash
# Start Flink JobManager and TaskManager in Docker
make up
make status

# Submit the job to the Docker Flink cluster
make submit-local
```

Stop the containers with `make down` or `./scripts/stop-all.sh`.

**Environment variables:**
- `FLINK_NET` - Compose network to join (default: `docker-compose_kafscale`)
- `KAFSCALE_BOOTSTRAP_SERVERS` - Bootstrap address inside that network (default: `broker:9092`)
- `SKIP_SEED=1` - Do not seed sample messages
- `BUILD_JAR=1` - Rebuild the JAR layer

### Mode 3: Kubernetes (kind cluster)

**Best for:** Testing production-like deployments
**Flink Logs:** `kubectl logs` commands

Install the KafScale operator first with the Helm steps in the [Kubernetes quickstart](https://kafscale.io/quickstart/). The manifests in `deploy/demo` then create a self-contained cluster named `kafscale` in the namespace `kafscale-demo`. The image is built locally and is not published to a registry.

Build the MinIO image once, because upstream MinIO images are no longer pullable. The demo uses it as local object storage:

```bash
docker build -f test/e2e/minio.Dockerfile -t kafscale-minio:local https://github.com/KafScale/platform.git#v2.2.0
kind load docker-image kafscale-minio:local --name <your kind cluster>
```

**One-command setup:**
```bash
KAFSCALE_KIND_CLUSTER=<your kind cluster> ./scripts/run-k8s-stack.sh
```

**Manual steps** (from the repository root):
```bash
docker build -t kafscale-flink-demo:dev tutorial/E30_flink-kafscale-demo
kind load docker-image kafscale-flink-demo:dev --name <your kind cluster>

kubectl apply -f deploy/demo/namespace.yaml
kubectl apply -f deploy/demo/s3-secret.yaml -f deploy/demo/minio.yaml
kubectl apply -f deploy/demo/kafscale-cluster.yaml -f deploy/demo/kafscale-topics.yaml
kubectl apply -f deploy/demo/flink-wordcount-app.yaml

# View logs
kubectl -n kafscale-demo logs deployment/flink-wordcount-app -f

# Clean up
kubectl -n kafscale-demo delete deployment flink-wordcount-app
```

**Environment variables:**
- `SKIP_BUILD=1` - Reuse existing Docker image

## Configuration

All settings can be overridden via environment variables:

### Connection & Topics
- `KAFSCALE_BOOTSTRAP_SERVERS` - Kafka bootstrap servers (default: `127.0.0.1:9093`; `broker:9092` for Docker mode)
- `KAFSCALE_TOPIC` - Input topic (default: `demo-topic-1`)
- `KAFSCALE_GROUP_ID` - Consumer group ID (default: `flink-wordcount-group`)
- `KAFSCALE_STARTING_OFFSETS` - Offset reset: `latest` or `earliest` (default: `earliest`, so seeded messages are counted)

### Flink Runtime
- `KAFSCALE_FLINK_REST_PORT` - Flink Web UI port (default: `8091`)
- `KAFSCALE_STATE_BACKEND` - State backend: `hashmap` or `rocksdb` (default: `hashmap`)
- `KAFSCALE_RESTART_ATTEMPTS` - Max restart attempts (default: `3`)
- `KAFSCALE_RESTART_DELAY_MS` - Delay between restarts (default: `10000`)

### Checkpointing
- `KAFSCALE_COMMIT_ON_CHECKPOINT` - Commit Kafka offsets on checkpoint (default: `false`)
- `KAFSCALE_CHECKPOINT_INTERVAL_MS` - Checkpoint interval (default: `60000`)
- `KAFSCALE_CHECKPOINT_MIN_PAUSE_MS` - Min pause between checkpoints (default: `500`)
- `KAFSCALE_CHECKPOINT_TIMEOUT_MS` - Checkpoint timeout (default: `600000`)
- `KAFSCALE_CHECKPOINT_DIR` - Checkpoint storage directory (default: `file:///tmp/flink-checkpoints`)

### Kafka Consumer Tuning
- `KAFSCALE_CONSUMER_MAX_POLL_INTERVAL_MS` - Max poll interval (default: `600000` - 10 min)
- `KAFSCALE_CONSUMER_MAX_POLL_RECORDS` - Max records per poll (default: `100`)
- `KAFSCALE_CONSUMER_SESSION_TIMEOUT_MS` - Session timeout (default: `60000`)
- `KAFSCALE_CONSUMER_HEARTBEAT_INTERVAL_MS` - Heartbeat interval (default: `20000`)

### Kafka Sink (Output)
- `KAFSCALE_SINK_ENABLED` - Enable Kafka sink (default: `true`)
- `KAFSCALE_SINK_TOPIC` - Output topic (default: `demo-topic-1-counts`)
- `KAFSCALE_SINK_ENABLE_IDEMPOTENCE` - Enable idempotent producer (default: `false`). To turn it on, set `KAFSCALE_SINK_ENABLE_IDEMPOTENCE=true` with `KAFSCALE_SINK_DELIVERY_GUARANTEE=at-least-once`. Exactly-once is not supported.

### Profile Selection
- `KAFSCALE_PROFILE` or `KAFSCALE_SETUP_PROFILE` - Profile: `default`, `cluster`, or `local-lb`
- `KAFSCALE_CONFIG_DIR` - Config directory for container runs (default: `/app/config`)

**Profiles:**
- `default` - Compose quickstart proxy on `127.0.0.1:9093`
- `cluster` - In-cluster broker at `kafscale-broker:9092`
- `local-lb` - Remote broker via load balancer on `localhost:59092`

## Expected Output

### Console Output

The job prints running word counts grouped by field type:

```
header | authorization => 5
key | order => 12
value | widget => 9
stats | no-key => 3
stats | no-header => 7
stats | no-value => 2
```

**Field types:**
- `header | <word>` - Words found in Kafka message headers
- `key | <word>` - Words found in message keys
- `value | <word>` - Words found in message values
- `stats | no-*` - Counters for messages missing that field

### Kafka Sink Output

When `KAFSCALE_SINK_ENABLED=true` (default), counts are written to Kafka topic `demo-topic-1-counts`.

**Output message format:**
- **Key**: `<field>|<word>` (e.g., `header|authorization`)
- **Value**: Count as string (e.g., `"5"`)

**Sink configuration (KafScale compatible):**
- Delivery guarantee: `none` (transactions and exactly-once are not supported)
- Idempotence: `false` by default (can be enabled)
- Commits on checkpoint: `false` (disabled)

**Consumer tuning (optimized for stability):**
- Max poll interval: `600000ms` (10 minutes - prevents rebalances during slow processing)
- Max poll records: `100` (smaller batches reduce memory pressure)
- Session timeout: `60000ms` (1 minute)
- Heartbeat interval: `20000ms` (20 seconds)

## Monitoring & Verification

### Flink Web UI

**Standalone mode:** [http://localhost:8091](http://localhost:8091)
**Docker mode:** [http://localhost:8081](http://localhost:8081)

The Web UI provides:
- Job status and uptime
- Task metrics and parallelism
- Checkpoint statistics
- Exception history
- Task manager details

### REST API Checks

```bash
# Check Flink cluster status (standalone)
curl http://localhost:8091/overview

# Check Flink cluster status (Docker)
curl http://localhost:8081/overview

# List running jobs (Docker)
docker run --rm --network docker-compose_kafscale flink:1.18.1-scala_2.12 \
  flink list -m flink-jobmanager:8081
```

### Verify Sink Output

```bash
kcat -C -b 127.0.0.1:9093 -t demo-topic-1-counts -o beginning -e -f '%k %s\n'
```

## Troubleshooting

### Job Fails to Start

**Symptom:** `Unable to connect to Kafka broker`

**Fix:**
1. Verify KafScale is running: `docker compose ps` in `platform/deploy/docker-compose`
2. Check bootstrap server config matches your profile
3. Test connectivity: `nc -zv 127.0.0.1 9093`

### No Output in Console

**Symptom:** Job starts but no word counts appear

**Possible causes:**
- **Topic is empty**: Send test messages with the helper script
- **Starting offsets set to `latest`**: The default is `earliest`. If you overrode it, set `KAFSCALE_STARTING_OFFSETS=earliest`
- **Job hasn't processed records yet**: Check Flink Web UI for records consumed metric

### Consumer Rebalances Frequently

**Symptom:** Logs show `Rebalance triggered` messages

**Fix:** Increase `KAFSCALE_CONSUMER_MAX_POLL_INTERVAL_MS` (default is already 10 minutes, but increase if needed)

### Checkpoint Failures

**Symptom:** `Checkpoint expired before completing`

**Fix:**
- Increase `KAFSCALE_CHECKPOINT_TIMEOUT_MS` (default: 10 minutes)
- Check disk space for checkpoint directory
- Reduce `KAFSCALE_CHECKPOINT_INTERVAL_MS` to checkpoint less frequently

### Docker Network Issues

**Symptom:** Job in Docker can't reach broker on host

**Fix:** Use `make submit-local` instead of `make submit` (uses host network mode)

### Kubernetes Pod CrashLoopBackOff

**Symptom:** Pod restarts repeatedly

**Fix:**
1. Check logs: `kubectl -n kafscale-demo logs deployment/flink-wordcount-app`
2. Verify profile is set to `cluster`: `KAFSCALE_PROFILE=cluster`
3. Ensure KafScale service is accessible: `kubectl -n kafscale-demo get svc kafscale-broker`

## Limitations & Considerations

### Production Readiness Gaps

1. **Weak delivery guarantees**: Sink uses `delivery.guarantee=none` for KafScale compatibility
   - **Impact**: No exactly-once semantics, potential duplicate/lost counts
   - **Fix**: Use `at-least-once` or deploy with a Kafka that supports transactions

2. **Checkpoint commits disabled**: `commit-offsets-on-checkpoint=false` by default
   - **Impact**: Consumer offsets not committed, job restarts from configured starting offset
   - **Fix**: Enable with `KAFSCALE_COMMIT_ON_CHECKPOINT=true` for exactly-once with Kafka

3. **No partitioning strategy**: Sink writes to random partitions
   - **Impact**: No ordering guarantees for same keys
   - **Fix**: Implement custom `KafkaRecordSerializationSchema` with key-based partitioning

4. **Limited offset initialization**: Only supports `latest` or `earliest`
   - **Impact**: Can't resume from specific timestamp or committed offset
   - **Fix**: Extend to support `OffsetsInitializer.committedOffsets()` and `OffsetsInitializer.timestamp()`

5. **Preflight AdminClient check**: Job requires cluster metadata access on startup
   - **Impact**: Restricted Kafka clusters with ACLs may fail
   - **Fix**: Make preflight check optional with env flag

6. **Local Web UI for standalone**: Uses `createLocalEnvironmentWithWebUI()`
   - **Impact**: Not suitable for production remote clusters
   - **Fix**: Use proper Flink cluster (standalone, YARN, K8s) for production

### Architectural Limitations

- **Single parallelism**: Job runs with parallelism=1 for simplicity
- **No windowing**: Counts are global, not time-windowed
- **No watermarks**: No event-time processing or late data handling
- **HashMap state backend**: Default state backend doesn't support large state or savepoints
- **No external storage**: Counts only in Flink state + Kafka sink, no database persistence

## Next Level Extensions

### Reliability & Fault Tolerance
- **RocksDB state backend**: Enable with `KAFSCALE_STATE_BACKEND=rocksdb` for large state support
- **Savepoint workflows**: Implement manual and periodic savepoint triggers
- **Exactly-once delivery**: Not supported. Use at-least-once with `KAFSCALE_SINK_ENABLE_IDEMPOTENCE=true` and `KAFSCALE_SINK_DELIVERY_GUARANTEE=at-least-once`
- **Commit on checkpoint**: Enable `KAFSCALE_COMMIT_ON_CHECKPOINT=true` for offset commits

### Processing & Analytics
- **Windowing**: Add tumbling/sliding windows for time-based aggregations (e.g., word counts per minute)
- **Watermarks**: Implement watermark strategies for event-time processing
- **Multiple aggregations**: Track min/max/avg in addition to counts
- **Pattern detection**: Use CEP library for complex event patterns

### Deployment & Operations
- **Flink Kubernetes Operator**: Deploy with FlinkDeployment CRD for auto-scaling and savepoint management
- **External sinks**: Add database sink (PostgreSQL, Cassandra) for long-term storage
- **Metrics & Monitoring**: Expose custom Flink metrics to Prometheus
- **Security**: Add SASL/SSL for Kafka connections, Kerberos authentication

### Scalability
- **Increase parallelism**: Scale to multiple task slots for higher throughput
- **Partitioned sink**: Implement key-based partitioning for ordered writes
- **Async I/O**: Use async Kafka sink for better throughput
- **State TTL**: Configure state time-to-live to prevent unbounded growth
