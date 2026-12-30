#!/bin/bash
set -e
REPS=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.replicas}')
READY=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.status.readyReplicas}')
[[ "$REPS" == "3" && "$READY" == "3" ]] || { echo "Expected 3/3 replicas, got spec=$REPS ready=$READY"; exit 1; }
echo "Replicas 3/3 ready"
exit 0
