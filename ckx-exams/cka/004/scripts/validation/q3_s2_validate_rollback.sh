#!/bin/bash
set -e
IMG=$(kubectl get deploy webapp -n q03-rollout -o jsonpath='{.spec.template.spec.containers[0].image}')
READY=$(kubectl get deploy webapp -n q03-rollout -o jsonpath='{.status.readyReplicas}')
RS_COUNT=$(kubectl get rs -n q03-rollout --no-headers | wc -l)
[[ "$IMG" == "nginx:1.26-alpine" ]] || { echo "Expected rolled-back image nginx:1.26-alpine, got '$IMG'"; exit 1; }
[[ "$READY" == "3" ]] || { echo "Expected 3 ready replicas, got '$READY'"; exit 1; }
[[ "$RS_COUNT" -ge 2 ]] || { echo "Expected >=2 ReplicaSets in rollout history, got $RS_COUNT"; exit 1; }
echo "Rollback history and final image verified"
exit 0
