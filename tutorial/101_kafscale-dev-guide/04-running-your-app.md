# Running Your Application: Spring Boot (E20)

Now that you have verified the Compose stack in [Chapter 2](02-quick-start.md), we run the Spring Boot demo app (E20) against it. The last section shows how the same app runs against a Kubernetes install.

> **Note**: Keep the Compose stack from [Chapter 2](02-quick-start.md) running. If you stopped it, start it again with `docker compose up -d --wait` in `platform/deploy/docker-compose`.

## Step 1: Run the E20 Demo

**Estimated time**: 5-10 minutes (first-time build may take longer)

From the `onboarding-tutorials` checkout:

```bash
cd tutorial/E20_spring-boot-kafscale-demo
mvn clean package
java -jar target/spring-boot-kafscale-demo-1.0.0.jar
```

The default profile connects to the proxy on `127.0.0.1:9093`. When it starts, you can open:
- **Spring Boot Demo (E20)**: [http://localhost:8093](http://localhost:8093)
- **KafScale Console**: [http://127.0.0.1:3080/ui/](http://127.0.0.1:3080/ui/)

![KafScale Demo App - Kafka Client Configs](images/image-02.png)

## Step 2: Exercise the E20 Demo API

**Send an Order:**
```bash
curl -X POST http://localhost:8093/api/orders \
  -H "Content-Type: application/json" \
  -d '{"product": "Widget", "quantity": 5}'
```

**Check Health:**
```bash
curl http://localhost:8093/api/orders/health
curl http://localhost:8093/actuator/health
```

**Expected response** from the first call: `OK`. The second returns `{"status":"UP"}`.

In the application log, look for:
```
Sending order to KafScale: Order{orderId='...', product='Widget', quantity=5}
Order sent successfully: ... to partition 0
Received order from KafScale: Order{orderId='...', product='Widget', quantity=5}
```

You can also list the consumed orders with `curl http://localhost:8093/api/orders`.

![KafScale Demo App - Cluster Infos](images/image-03.png)

## Run E20 as a Docker Container

Build a local image. It is not published to a registry:

```bash
docker build -t kafscale-spring-demo:dev .
```

The proxy advertises `127.0.0.1:9093`, which a container cannot reach. Join the Compose network and use the broker service instead. The network is named `<compose project>_kafscale`, which is `docker-compose_kafscale` for the quickstart directory:

```bash
docker run --rm -p 8093:8093 \
  --network docker-compose_kafscale \
  -e SPRING_KAFKA_BOOTSTRAP_SERVERS=broker:9092 \
  -e SPRING_KAFKA_ADMIN_PROPERTIES_BOOTSTRAP_SERVERS=broker:9092 \
  kafscale-spring-demo:dev
```

## Clean Up

Stop the app with `Ctrl+C`, then stop the stack:

```bash
cd platform/deploy/docker-compose
docker compose down
```

## Connecting Your Own Application

To connect your own apps from the host to the Compose stack:

- **Bootstrap Server**: `127.0.0.1:9093`
- **Security Protocol**: `PLAINTEXT`

**Example `application.properties`:**
```properties
spring.kafka.bootstrap-servers=127.0.0.1:9093
```

> **Note:** The stack exposes one address per network context. Host clients use `127.0.0.1:9093`. Containers on the Compose network use `broker:9092`.

## Running Against Kubernetes

To run the same app against a Kubernetes install, follow the [Kubernetes and Helm quickstart](https://kafscale.io/quickstart/). It creates the namespace `kafscale` and a cluster named `demo`.

The broker advertises per-pod names such as `demo-broker-0.demo-broker-headless.kafscale.svc.cluster.local:9092`. These resolve only inside the cluster, so `kubectl port-forward` to the broker cannot work. Run the application as a Pod in the same cluster, use the `cluster` profile and set the Service name:

```yaml
env:
  - name: SPRING_PROFILES_ACTIVE
    value: cluster
  - name: SPRING_KAFKA_BOOTSTRAP_SERVERS
    value: demo-broker.kafscale.svc.cluster.local:9092
  - name: SPRING_KAFKA_ADMIN_PROPERTIES_BOOTSTRAP_SERVERS
    value: demo-broker.kafscale.svc.cluster.local:9092
```

`deploy/demo/spring-boot-app.yaml` is a ready example for the self-contained stack in `deploy/demo`.

## Which Deployment Mode Fits?

Use these questions to decide which Spring Boot profile (or deployment path) fits best:

1. Do you want the app and KafScale in the same Kubernetes cluster for staging/production? Use the `cluster` profile.
2. Are you developing locally and want the simplest setup? Use the `default` profile against the Compose stack.
3. Do you need to run the app locally but connect to a remote cluster? Provide your own load balancer and use `local-lb`.
4. Do you need in-cluster DNS names like the broker Service, or the host address `127.0.0.1:9093`? Pick the profile for the network you run in.

## What You Should Know Now

Before moving to the next chapter, verify you can:

- [ ] Run the E20 app against the Compose stack
- [ ] Send an order with `POST /api/orders` and see it consumed
- [ ] Understand which profile to use (default, cluster, or local-lb)
- [ ] Read logs to verify messages are being produced and consumed
- [ ] Choose the right deployment mode for your use case

**Checkpoint**: If you saw "Received order from KafScale" in the logs, your Spring Boot app is working with KafScale!

**Next**: [Troubleshooting](05-troubleshooting.md) →
