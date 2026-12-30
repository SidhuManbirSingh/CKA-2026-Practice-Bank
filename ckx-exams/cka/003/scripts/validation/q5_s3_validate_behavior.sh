#!/bin/bash
set -e
WIN=$(kubectl get hpa web-hpa -n q05-hpa -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}')
[[ "$WIN" == "30" ]] || { echo "scaleDown.stabilizationWindowSeconds is '$WIN', expected '30'"; exit 1; }
echo "HPA scaleDown stabilization window verified"
exit 0
