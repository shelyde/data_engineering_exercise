#!/bin/bash

if command -v docker-compose &> /dev/null; then
    COMPOSE="docker-compose"
else
    COMPOSE="docker compose"
fi

$COMPOSE up -d

docker exec -it $(docker ps | grep 'bitnamilegacy/kafka' | awk '{print $1}') kafka-topics.sh --create \
  --topic my-topic \
  --bootstrap-server localhost:9092 \
  --partitions 100 \
  --replication-factor 1

docker load -i my-kafka-producer.tar

docker load -i my-kafka-consumer.tar

docker run -d --rm --network for_candidate_kafka-net -e EXEC_ENV=prod -p 8000:8000 my-kafka-producer:1.0

docker run -d --rm --network for_candidate_kafka-net -e EXEC_ENV=prod -p 8001:8001 my-kafka-consumer:1.0

