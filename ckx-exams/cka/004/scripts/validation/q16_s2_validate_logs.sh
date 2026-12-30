#!/bin/bash
set -e
PHASE=$(kubectl get pod log-processor -n q16-multicontainer-debug -o jsonpath='{.status.phase}')
[[ "$PHASE" == "Running" ]] || { echo "Pod log-processor phase is '$PHASE', expected 'Running'"; exit 1; }
kubectl logs log-processor -n q16-multicontainer-debug -c reader --tail=10 | grep -q "log-entry-ok" || { echo "Reader container logs missing 'log-entry-ok'"; exit 1; }
echo "Multi-container reader log streaming verified"
exit 0
