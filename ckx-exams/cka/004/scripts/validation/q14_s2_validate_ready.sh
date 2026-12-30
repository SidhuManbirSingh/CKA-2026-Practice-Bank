#!/bin/bash
set -e
READY=$(kubectl get deploy buggy-web -n q14-probes-oom -o jsonpath='{.status.readyReplicas}')
[[ "$READY" == "1" ]] || { echo "Deployment buggy-web readyReplicas is '$READY', expected '1'"; exit 1; }
echo "Deployment buggy-web is healthy and Ready"
exit 0
