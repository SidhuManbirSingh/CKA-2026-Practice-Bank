#!/bin/bash
set -e

CAP=$(kubectl get pv manual-pv -o jsonpath='{.spec.capacity.storage}')
AM=$(kubectl get pv manual-pv -o jsonpath='{.spec.accessModes[0]}')
RP=$(kubectl get pv manual-pv -o jsonpath='{.spec.persistentVolumeReclaimPolicy}')
SC=$(kubectl get pv manual-pv -o jsonpath='{.spec.storageClassName}')
HP=$(kubectl get pv manual-pv -o jsonpath='{.spec.hostPath.path}')

if [[ "$CAP" != "500Mi" || "$AM" != "ReadWriteOnce" || "$RP" != "Retain" || "$SC" != "manual" || "$HP" != "/mnt/d02-data" ]]; then
  echo "PV mismatch: cap=$CAP am=$AM reclaim=$RP sc=$SC hostPath=$HP"
  exit 1
fi

echo "PV manual-pv validation passed"
exit 0
