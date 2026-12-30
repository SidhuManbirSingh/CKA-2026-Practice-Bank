#!/bin/bash
set -e
READY=$(kubectl get deploy web-aff -n q07-affinity -o jsonpath='{.status.readyReplicas}')
[[ "$READY" == "2" ]] || { echo "Expected 2 ready replicas for web-aff, got '$READY'"; exit 1; }
echo "Deployment web-aff ready (2/2)"
exit 0
