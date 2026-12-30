#!/bin/bash
set -e

KEY=$(kubectl get secret api-secret -n d10-debug -o jsonpath='{.data.API_KEY}')
if [[ -z "$KEY" ]]; then
  echo "Secret api-secret missing key API_KEY"
  exit 1
fi

READY=$(kubectl get deploy config-err-app -n d10-debug -o jsonpath='{.status.readyReplicas}')
if [[ "$READY" != "1" ]]; then
  echo "Deployment config-err-app is not Ready (readyReplicas=$READY)"
  exit 1
fi

echo "config-err-app fix validation passed"
exit 0
