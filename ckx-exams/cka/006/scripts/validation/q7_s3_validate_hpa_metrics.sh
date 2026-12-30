#!/bin/bash
set -e

MTYPE=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.metrics[0].type}')
MNAME=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.metrics[0].resource.name}')
TTYPE=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.metrics[0].resource.target.type}')
UTIL=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.metrics[0].resource.target.averageUtilization}')

if [[ "$MTYPE" != "Resource" || "$MNAME" != "cpu" || "$TTYPE" != "Utilization" || "$UTIL" != "50" ]]; then
  echo "HPA metric mismatch: type=$MTYPE name=$MNAME target=$TTYPE util=$UTIL"
  exit 1
fi

echo "HPA CPU metric validation passed"
exit 0
