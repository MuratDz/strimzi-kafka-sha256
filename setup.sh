#!/usr/bin/env bash
set -euo pipefail

NAMESPACE_KAFKA=kafka
NAMESPACE_APP=mpqa
CLUSTER_NAME=${KIND_CLUSTER_NAME:-kafkatest}
KIND_IMAGE=${KIND_IMAGE:-kindest/node-arm64:v1.30.10}

echo "=== 0. Create Kind cluster ==="
if ! kind get clusters 2>/dev/null | grep -q "^${CLUSTER_NAME}$"; then
  kind create cluster --name "$CLUSTER_NAME" --image "$KIND_IMAGE" --config kind-config.yaml
  echo "  Waiting for cluster to be ready..."
  kubectl wait node --all --for=condition=Ready --timeout=120s
fi

echo "=== 1. Install Strimzi operator ==="
kubectl create namespace "$NAMESPACE_KAFKA" --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "https://strimzi.io/install/latest?namespace=$NAMESPACE_KAFKA"

echo "=== 2. Install ingress-nginx for Kind ==="
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

echo "=== 3. Create Kafka cluster ==="
kubectl apply -f kafka.yaml

echo "=== 4. Build and load java-app image ==="
docker build -t java-app:latest java-app/
kind load docker-image --name "$CLUSTER_NAME" java-app:latest

echo "=== 5. Deploy java-app ==="
kubectl apply -f java-app/deployment.yaml

echo "=== 6. Wait for Kafka to be ready ==="
kubectl wait kafka/mpqa -n "$NAMESPACE_KAFKA" --for=condition=Ready --timeout=300s

echo "=== 7. Create SCRAM user ==="
kubectl delete job/kafka-scram-user-setup -n "$NAMESPACE_APP" --ignore-not-found=true
kubectl apply -f java-app/kafka-user-setup.yaml
kubectl wait job/kafka-scram-user-setup -n "$NAMESPACE_APP" --for=condition=Complete --timeout=60s

echo "=== 8. Deploy AKHQ ==="
kubectl apply -f akhq/manifests.yaml -n "$NAMESPACE_KAFKA"
kubectl apply -f akhq/ingress.yaml

echo "=== Done ==="
echo "Open: http://akhq.kafka.local/"