<img width="1536" height="1024" alt="image" src="https://github.com/user-attachments/assets/b14445e5-58cd-4364-bbdd-cf6a8250896a" />

# Overview

This repository contains a complete onboarding and tutorial suite for KafScale. It includes a step-by-step developer guide, runnable demos (Java, Spring Boot, Flink, Spark, and Node.js), a claims registry for technical accuracy, and publishing workflows for turning the tutorial into external content.

## Start Here

Start KafScale locally with the Docker Compose quickstart (proxy on `127.0.0.1:9093`), then run the demos in this repository against it:

```bash
git clone https://github.com/KafScale/platform.git
(cd platform/deploy/docker-compose && docker compose up -d --wait)
```

See [Try KafScale locally](https://kafscale.io/local-quickstart/) for details and [Kubernetes and Helm quick start](https://kafscale.io/quickstart/) for a cluster install.

**Prerequisites:** Docker with Compose v2.20+, JDK 17+, Maven 3.6+, `kcat`, `lsof`, Node.js 18+ (E50 only) and Apache Spark 3.5.x (E40 only). `kubectl`, `kind` and `helm` are needed only for the Kubernetes chapters.

- Read the core guide: `tutorial/101_kafscale-dev-guide/README.md`
- Follow the chapter flow: `tutorial/101_kafscale-dev-guide/SUMMARY.md`

## What’s Inside

- **Core tutorial**: `tutorial/101_kafscale-dev-guide/`  
  Chapters 1 to 6 cover the Compose quickstart, Spring Boot configuration, running the Spring Boot demo, troubleshooting, and next steps.
- **Exercises**:
  - `tutorial/E10_java-kafka-client-demo/` — Java client demo (E10)
  - `tutorial/E20_spring-boot-kafscale-demo/` — Spring Boot demo (E20)
  - `tutorial/E30_flink-kafscale-demo/` — Flink word count demo (E30)
  - `tutorial/E40_spark-kafscale-demo/` — Spark word count demo (E40)
  - `tutorial/E50_JS-kafscale-demo/` — KafkaJS agent-simulation demo (E50)
- **Claims registry**: `tutorial/claims/`  
  Reference registry for architectural, compatibility, and limitation claims. It is not linked from the developer guide.
- **Publishing workflows**: `tutorial/docuflow/`  
  Process docs for drafting, reviewing, and publishing tutorial content.
- **Agent prompts**: `tutorial/agents/`  
  Specialized prompts for drafting, review, and distribution tasks.
- **Drafts**: `tutorial/publication-drafts/`  
  Prewritten blog/newsletter/LinkedIn/talk drafts based on the tutorial.

## Quick Orientation

If you’re new to KafScale, start with:

1. `tutorial/101_kafscale-dev-guide/01-introduction.md`
2. `tutorial/101_kafscale-dev-guide/02-quick-start.md` (Compose quickstart + E10)
3. `tutorial/101_kafscale-dev-guide/03-spring-boot-configuration.md`
4. `tutorial/101_kafscale-dev-guide/04-running-your-app.md` (Spring Boot demo + E20)

Optional stream-processing add-ons:

- `tutorial/101_kafscale-dev-guide/07-flink-wordcount-demo.md` (E30)
- `tutorial/101_kafscale-dev-guide/08-spark-wordcount-demo.md` (E40)

## Key Constraints to Keep in Mind

The tutorial is careful to call out limitations from the claims registry, including:

- Kafka transactions and exactly-once semantics are not supported.
- Log compaction is not supported.
- Object storage adds latency compared to local disk.

For the authoritative statements, see:

- `tutorial/claims/README.md`
- `tutorial/claims/limitations.md`
- `tutorial/claims/kafka-compatibility.md`
- `tutorial/claims/kafscale-architecture.md`

## Notes

- The root `README.md` is meant as a directory map; the authoritative instructions live in the tutorial and demo READMEs.
- Each demo folder includes its own prerequisites and run steps.
