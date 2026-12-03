# Quick Start: Docker Compose + E10

This section starts KafScale with the Docker Compose development stack from the [local quickstart](https://kafscale.io/local-quickstart/) and runs the E10 Java client against it. The platform runs in containers, so you need no Go toolchain, Kubernetes cluster or cloud account.

## Overview

The Compose stack runs:

- **etcd**: Metadata storage
- **MinIO**: S3-compatible object storage for local testing
- **KafScale Broker**: Stateless broker
- **KafScale Proxy**: The Kafka endpoint for host clients, on `127.0.0.1:9093`
- **KafScale Console**: UI for inspecting the cluster

Product images default to the published `v2.2.0` tag.

## Step 1: Start the Stack

```bash
git clone https://github.com/KafScale/platform.git
cd platform/deploy/docker-compose
docker compose up -d --wait
curl -fsS http://127.0.0.1:9094/readyz
```

> **Note:** MinIO is built inside Docker on first use, which can take several minutes.

Host ports bind to the IPv4 loopback address only, and the proxy advertises `127.0.0.1:9093`. Use `127.0.0.1` rather than `localhost`: on hosts where `localhost` resolves to `::1` first, clients try an address that nothing listens on.

### System Check

```bash
docker compose ps
printf 'hello from KafScale\n' | kcat -P -b 127.0.0.1:9093 -t quickstart
kcat -C -b 127.0.0.1:9093 -t quickstart -o beginning -c 1 -e
```

All services should be healthy, and kcat should print the message back.

## Step 2: Get the Tutorial Code

In another terminal:

```bash
git clone https://github.com/KafScale/onboarding-tutorials.git
cd onboarding-tutorials
```

## Step 3: Run the E10 Java Client Demo

**Estimated time**: 5-10 minutes (first-time build may take longer)

```bash
cd tutorial/E10_java-kafka-client-demo
mvn clean package exec:java
```

What it does:
- Connects to `127.0.0.1:9093`
- Creates a topic `demo-topic-1`
- Produces 25 messages with `acks=all` and idempotence enabled
- Consumes 5 messages
- Prints cluster metadata

**Verify success**:
You should see:
- ✅ "Sent message: key=key-0 value=message-0 partition=0 offset=0"
- ✅ "Received message: key=key-0 value=message-0 partition=0 offset=0"
- ✅ "Successfully consumed 5 messages."

You can also read the stored records back:

```bash
kcat -C -b 127.0.0.1:9093 -t demo-topic-1 -o beginning -e
```

If you see connection errors, check [Troubleshooting](05-troubleshooting.md).

## Step 4: Managing the Stack

```bash
docker compose logs --tail=100 broker proxy
docker compose down
```

`down` keeps the local data volumes. `docker compose down -v` also deletes the stored data.

### Accessing Interfaces

- **KafScale Console**: [http://127.0.0.1:3080/ui/](http://127.0.0.1:3080/ui/) (user `kafscaleadmin`, password `kafscale`)
- **MinIO Console**: [http://127.0.0.1:9001](http://127.0.0.1:9001) (User/Pass: `minioadmin`)
- **Proxy health**: [http://127.0.0.1:9094/readyz](http://127.0.0.1:9094/readyz)

## Troubleshooting

If the stack does not start, check:
1.  **Ports**: Ensure ports `9092`, `9093`, `9094`, `3080`, `8080`, `9000`, `9001` and `2379` are free (`lsof -i :9093` shows what uses a port).
2.  **Docker Resources**: Ensure Docker has enough memory (recommended: 4GB+).
3.  **Compose version**: `docker compose version` must report v2.20 or later.

## What You Should Know Now

Before moving to the next chapter, verify you can:

- [ ] Start the Compose stack and see all services healthy
- [ ] Run the E10 Java client demo successfully
- [ ] Verify messages were produced and consumed
- [ ] Access the KafScale Console UI
- [ ] Stop the stack with `docker compose down`

**Checkpoint**: If E10 produced and consumed messages successfully, you're ready to proceed!

## Next Steps

Next, we'll configure a Spring Boot application and run it against the stack (E20).

**Next**: [Spring Boot Configuration](03-spring-boot-configuration.md) →
