# Spring Boot Demo Configuration

This document describes how to point the Spring Boot application at KafScale in the supported environments.

## Local run with the Docker Compose quickstart

Start the stack from the [local quickstart](https://kafscale.io/local-quickstart/). The proxy advertises `127.0.0.1:9093` to host clients.

```bash
git clone https://github.com/KafScale/platform.git
(cd platform/deploy/docker-compose && docker compose up -d --wait)
mvn spring-boot:run
```

The default profile in `src/main/resources/application.yml` uses `127.0.0.1:9093`. Use `127.0.0.1` rather than `localhost`: on hosts where `localhost` resolves to `::1` first, the client tries an address that nothing listens on.

Override the address with `SPRING_KAFKA_BOOTSTRAP_SERVERS` and `SPRING_KAFKA_ADMIN_PROPERTIES_BOOTSTRAP_SERVERS`.

## Docker container

Build the image locally. There is no published image:

```bash
docker build -t kafscale-spring-demo:dev .
```

Container clients cannot use `127.0.0.1:9093`. Join the Compose network and use the broker service, `broker:9092`:

```bash
docker run --rm -p 8093:8093 \
  --network docker-compose_kafscale \
  -e SPRING_KAFKA_BOOTSTRAP_SERVERS=broker:9092 \
  -e SPRING_KAFKA_ADMIN_PROPERTIES_BOOTSTRAP_SERVERS=broker:9092 \
  kafscale-spring-demo:dev
```

The network is named `<compose project>_kafscale`. Run `docker network ls` if your project directory has another name.

## Kubernetes Pod

Install KafScale with the [Kubernetes and Helm quickstart](https://kafscale.io/quickstart/). Broker pods advertise per-pod names such as `demo-broker-0.demo-broker-headless.kafscale.svc.cluster.local:9092`, which resolve only inside the cluster. `kubectl port-forward` to the broker cannot work, so the application has to run in a Pod.

The `cluster` profile connects to `kafscale-broker:9092`. For the quickstart cluster named `demo`, set the Service name in the Deployment:

```yaml
env:
  - name: SPRING_PROFILES_ACTIVE
    value: cluster
  - name: SPRING_KAFKA_BOOTSTRAP_SERVERS
    value: demo-broker.kafscale.svc.cluster.local:9092
  - name: SPRING_KAFKA_ADMIN_PROPERTIES_BOOTSTRAP_SERVERS
    value: demo-broker.kafscale.svc.cluster.local:9092
```

`deploy/demo/spring-boot-app.yaml` is a ready example for the self-contained stack in `deploy/demo`, which creates a cluster named `kafscale` in the namespace `kafscale-demo`.
