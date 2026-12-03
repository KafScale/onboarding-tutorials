SHELL := /bin/bash

FLINK_IMAGE ?= flink:1.18.1-scala_2.12
FLINK_NET ?= docker-compose_kafscale
FLINK_JOBMANAGER ?= flink-jobmanager
FLINK_TASKMANAGER ?= flink-taskmanager
FLINK_REST_HOST ?= $(FLINK_JOBMANAGER)
FLINK_REST_PORT ?= 8081

JAR_PATH := target/flink-kafscale-demo.jar
MAIN_CLASS := com.example.kafscale.flink.WordCountJob

MVN_CMD ?= mvn

KAFSCALE_BOOTSTRAP_SERVERS ?= broker:9092
KAFSCALE_SETUP_PROFILE ?= default
KAFSCALE_STARTING_OFFSETS ?= earliest

.PHONY: help build-jar build-jar-standalone run-jar-standalone docker-net up down submit submit-local logs clean status

help:
	@echo "Targets:"
	@echo "  build-jar  Build the Flink job jar (standalone profile, resources on classpath)"
	@echo "  build-jar-standalone  Alias for build-jar"
	@echo "  run-jar-standalone    Run jar locally (no Docker), using standalone profile"
	@echo "  up         Start Flink standalone (JobManager + TaskManager) in Docker"
	@echo "  down       Stop and remove the Flink containers"
	@echo "  submit     Submit the job jar to the Flink JobManager"
	@echo "  submit-local Submit the job jar to the Compose quickstart broker (broker:9092 on the Compose network)"
	@echo "  status     Check JobManager REST endpoint"
	@echo "  logs       Tail Flink JobManager logs"

build-jar:
	@if [[ "$(BUILD_JAR)" == "1" ]]; then \
		$(MVN_CMD) -Pstandalone -DskipTests package; \
	elif [[ -f $(JAR_PATH) ]]; then \
		echo "Jar exists. Set BUILD_JAR=1 to rebuild."; \
	else \
		$(MVN_CMD) -Pstandalone -DskipTests package; \
	fi

build-jar-standalone: build-jar

run-jar-standalone: build-jar-standalone
	java -jar target/flink-kafscale-demo.jar

# Create a dedicated network so the Flink containers can resolve each other

docker-net:
	@docker network inspect $(FLINK_NET) >/dev/null 2>&1 || { echo "Docker network $(FLINK_NET) not found. Start the Compose quickstart first, or set FLINK_NET." >&2; exit 1; }

up: docker-net
	@docker ps -a --format '{{.Names}}' | grep -q '^$(FLINK_JOBMANAGER)$$' \
		&& echo "JobManager container $(FLINK_JOBMANAGER) already exists; reusing it." \
		|| docker run -d --name $(FLINK_JOBMANAGER) --network $(FLINK_NET) -p 8081:8081 \
			-e JOB_MANAGER_RPC_ADDRESS=$(FLINK_JOBMANAGER) $(FLINK_IMAGE) jobmanager
	@docker ps -a --format '{{.Names}}' | grep -q '^$(FLINK_TASKMANAGER)$$' \
		&& echo "TaskManager container $(FLINK_TASKMANAGER) already exists; reusing it." \
		|| docker run -d --name $(FLINK_TASKMANAGER) --network $(FLINK_NET) \
			-e JOB_MANAGER_RPC_ADDRESS=$(FLINK_JOBMANAGER) \
			-e FLINK_PROPERTIES="taskmanager.numberOfTaskSlots: 2" \
			$(FLINK_IMAGE) taskmanager

submit: build-jar
	@docker run --rm --network $(FLINK_NET) -v "$(PWD)/target:/jars" \
		-e KAFSCALE_BOOTSTRAP_SERVERS=$(KAFSCALE_BOOTSTRAP_SERVERS) -e KAFSCALE_FLINK_SUBMIT=true -e KAFSCALE_STARTING_OFFSETS=$(KAFSCALE_STARTING_OFFSETS) \
		$(FLINK_IMAGE) \
		flink run -m $(FLINK_REST_HOST):$(FLINK_REST_PORT) -c $(MAIN_CLASS) /jars/$(notdir $(JAR_PATH)) --profile=$(KAFSCALE_SETUP_PROFILE)

submit-local: build-jar
	@docker run --rm --network $(FLINK_NET) -v "$(PWD)/target:/jars" \
		-e KAFSCALE_BOOTSTRAP_SERVERS=$(KAFSCALE_BOOTSTRAP_SERVERS) -e KAFSCALE_FLINK_SUBMIT=true -e KAFSCALE_STARTING_OFFSETS=$(KAFSCALE_STARTING_OFFSETS) \
		$(FLINK_IMAGE) \
		flink run -m $(FLINK_REST_HOST):$(FLINK_REST_PORT) -c $(MAIN_CLASS) /jars/$(notdir $(JAR_PATH)) --profile=$(KAFSCALE_SETUP_PROFILE)

logs:
	@docker logs -f $(FLINK_JOBMANAGER)

status:
	@docker run --rm --network $(FLINK_NET) curlimages/curl:8.10.1 -fsS http://$(FLINK_REST_HOST):$(FLINK_REST_PORT)/overview >/dev/null \
		&& echo "Flink JobManager REST is up at http://$(FLINK_REST_HOST):$(FLINK_REST_PORT)" \
		|| echo "Flink JobManager REST is not reachable at http://$(FLINK_REST_HOST):$(FLINK_REST_PORT)"

down:
	-@docker rm -f $(FLINK_JOBMANAGER) $(FLINK_TASKMANAGER) >/dev/null 2>&1 || true

clean:
	$(MVN_CMD) -DskipTests clean
