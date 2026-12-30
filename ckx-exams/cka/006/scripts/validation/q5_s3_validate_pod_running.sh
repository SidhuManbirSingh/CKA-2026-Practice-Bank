#!/bin/bash
set -e

PHASE=$(kubectl get pod log-pod -n d05-sidecar -o jsonpath='{.status.phase}')
if [[ "$PHASE" != "Running" ]]; then
  echo "Pod log-pod is not Running (phase=$PHASE)"
  exit 1
fi

kubectl logs log-pod -n d05-sidecar -c log-reader | grep -q "initialized" || {
  echo "log-reader logs do not contain 'initialized'"
  exit 1
}

echo "Pod log-pod running and log streaming validation passed"
exit 0
