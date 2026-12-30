#!/bin/bash
set -e
SUCC=$(kubectl get job cleanup-job -n q05-jobs -o jsonpath='{.status.succeeded}')
COMP=$(kubectl get job cleanup-job -n q05-jobs -o jsonpath='{.spec.completions}')
[[ "$COMP" == "2" && "$SUCC" == "2" ]] || { echo "Expected cleanup-job completions=2 succeeded=2, got $COMP/$SUCC"; exit 1; }
echo "One-off Job cleanup-job verified"
exit 0
