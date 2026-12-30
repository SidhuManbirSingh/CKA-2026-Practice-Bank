#!/bin/bash
set -e

VAL=$(kubectl get cm app-config -n d10-debug -o jsonpath='{.data.app\.conf}')
if [[ "$VAL" != "ready" ]]; then
  echo "ConfigMap app-config key app.conf expected 'ready', got '$VAL'"
  exit 1
fi

READY=$(kubectl get deploy crash-app -n d10-debug -o jsonpath='{.status.readyReplicas}')
if [[ "$READY" != "1" ]]; then
  echo "Deployment crash-app is not Ready (readyReplicas=$READY)"
  exit 1
fi

echo "crash-app fix validation passed"
exit 0
