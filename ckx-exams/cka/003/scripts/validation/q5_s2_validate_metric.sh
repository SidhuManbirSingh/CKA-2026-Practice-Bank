#!/bin/bash
set -e
UTIL=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.spec.metrics[0].resource.target.averageUtilization}')
NAME=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.spec.metrics[0].resource.name}')
[[ "$NAME" == "cpu" && "$UTIL" == "50" ]] || { echo "Expected cpu averageUtilization 50, got $NAME/$UTIL"; exit 1; }
echo "HPA CPU target verified"
exit 0
