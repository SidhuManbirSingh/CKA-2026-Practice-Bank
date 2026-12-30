#!/bin/bash
set -e
PHASE=$(kubectl get pod logger -n q02-init-sidecar -o jsonpath='{.status.phase}')
[[ "$PHASE" == "Running" ]] || { echo "Pod logger phase is '$PHASE', expected 'Running'"; exit 1; }
kubectl logs logger -n q02-init-sidecar -c log-agent --tail=10 | grep -q "app running" || { echo "log-agent logs missing 'app running'"; exit 1; }
echo "Native sidecar logs verified"
exit 0
