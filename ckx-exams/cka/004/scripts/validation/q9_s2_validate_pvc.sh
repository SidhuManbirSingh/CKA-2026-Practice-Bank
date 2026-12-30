#!/bin/bash
set -e
PHASE=$(kubectl get pvc q09-retain-pvc -n q09-pv-retain -o jsonpath='{.status.phase}')
VOL=$(kubectl get pvc q09-retain-pvc -n q09-pv-retain -o jsonpath='{.spec.volumeName}')
[[ "$PHASE" == "Bound" && "$VOL" == "q09-retain-pv" ]] || { echo "PVC not bound to q09-retain-pv: $PHASE/$VOL"; exit 1; }
echo "PVC q09-retain-pvc bound"
exit 0
