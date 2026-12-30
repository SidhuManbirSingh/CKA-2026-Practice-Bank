#!/bin/bash
set -e

READY=$(kubectl get deploy web-app -n d06-resources -o jsonpath='{.status.readyReplicas}')
if [[ "$READY" != "2" ]]; then
  echo "Expected 2 ready replicas for web-app, got '$READY'"
  exit 1
fi

echo "Deployment web-app readiness validation passed"
exit 0
