#!/bin/bash
set -e
API=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.apiVersion}')
REF=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.spec.scaleTargetRef.name}')
MIN=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.spec.minReplicas}')
MAX=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.spec.maxReplicas}')
[[ "$API" == "autoscaling/v2" ]] || { echo "HPA apiVersion is '$API', expected 'autoscaling/v2'"; exit 1; }
[[ "$REF" == "web-hpa" && "$MIN" == "1" && "$MAX" == "4" ]] || { echo "Unexpected HPA target/min/max: $REF/$MIN/$MAX"; exit 1; }
echo "HPA target and replica range verified"
exit 0
