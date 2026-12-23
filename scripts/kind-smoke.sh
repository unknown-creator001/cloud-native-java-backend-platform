#!/usr/bin/env bash
set -euo pipefail
kind load docker-image java-platform:local --name java-learning
kubectl apply -f k8s/platform.yaml
kubectl apply -f k8s/pdb.yaml
kubectl rollout status deployment/java-platform -n java-learning --timeout=180s
kubectl -n java-learning port-forward svc/java-platform 18080:8080 > /tmp/java-platform-port-forward.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:18080/api/release | grep -q kubernetes; then
    curl -fsS http://127.0.0.1:18080/actuator/health/readiness
    exit 0
  fi
  sleep 1
done
kubectl -n java-learning get pods -o wide
kubectl -n java-learning logs deployment/java-platform --tail=80
exit 1
