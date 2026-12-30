#!/bin/bash
set -e
PHASE=$(kubectl get pod retain-pod -n q09-pv-retain -o jsonpath='{.status.phase}')
MOUNT=$(kubectl get pod retain-pod -n q09-pv-retain -o jsonpath='{.spec.containers[0].volumeMounts[0].mountPath}')
CLAIM=$(kubectl get pod retain-pod -n q09-pv-retain -o jsonpath='{.spec.volumes[0].persistentVolumeClaim.claimName}')
[[ "$PHASE" == "Running" && "$MOUNT" == "/data" && "$CLAIM" == "q09-retain-pvc" ]] || { echo "Pod mismatch: $PHASE/$MOUNT/$CLAIM"; exit 1; }
echo "Pod retain-pod running with PVC mounted at /data"
exit 0
