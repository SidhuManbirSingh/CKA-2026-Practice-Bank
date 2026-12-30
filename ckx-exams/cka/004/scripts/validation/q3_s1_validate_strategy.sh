#!/bin/bash
set -e
REPS=$(kubectl get deploy webapp -n q03-rollout -o jsonpath='{.spec.replicas}')
SURGE=$(kubectl get deploy webapp -n q03-rollout -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}')
UNAVAIL=$(kubectl get deploy webapp -n q03-rollout -o jsonpath='{.spec.strategy.rollingUpdate.maxUnavailable}')
[[ "$REPS" == "3" && "$SURGE" == "1" && "$UNAVAIL" == "0" ]] || { echo "Expected replicas=3 maxSurge=1 maxUnavailable=0, got $REPS/$SURGE/$UNAVAIL"; exit 1; }
echo "Deployment rollout strategy verified"
exit 0
