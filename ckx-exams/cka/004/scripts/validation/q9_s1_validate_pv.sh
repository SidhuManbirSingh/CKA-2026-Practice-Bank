#!/bin/bash
set -e
CAP=$(kubectl get pv q09-retain-pv -o jsonpath='{.spec.capacity.storage}')
RECLAIM=$(kubectl get pv q09-retain-pv -o jsonpath='{.spec.persistentVolumeReclaimPolicy}')
SC=$(kubectl get pv q09-retain-pv -o jsonpath='{.spec.storageClassName}')
[[ "$CAP" == "500Mi" && "$RECLAIM" == "Retain" && "$SC" == "q09-manual" ]] || { echo "PV mismatch: $CAP/$RECLAIM/$SC"; exit 1; }
echo "Static PV q09-retain-pv verified"
exit 0
