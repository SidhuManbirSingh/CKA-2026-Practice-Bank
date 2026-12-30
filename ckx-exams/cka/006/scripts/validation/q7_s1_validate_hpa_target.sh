#!/bin/bash
set -e

AV=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.apiVersion}')
TNAME=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.scaleTargetRef.name}')
TKIND=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.scaleTargetRef.kind}')
MIN=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.minReplicas}')
MAX=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.maxReplicas}')

if [[ "$AV" != "autoscaling/v2" || "$TKIND" != "Deployment" || "$TNAME" != "api-server" || "$MIN" != "1" || "$MAX" != "5" ]]; then
  echo "HPA mismatch: apiVersion=$AV target=$TKIND/$TNAME min=$MIN max=$MAX"
  exit 1
fi

echo "HPA target and bounds validation passed"
exit 0
