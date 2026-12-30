#!/bin/bash
set -e

PHASE=$(kubectl get pod manual-pod -n d02-pv-retain -o jsonpath='{.status.phase}')
VNAME=$(kubectl get pod manual-pod -n d02-pv-retain -o jsonpath='{range .spec.volumes[*]}{.name}:{.persistentVolumeClaim.claimName}{"\n"}{end}' | grep ':manual-pvc$' | cut -d: -f1 | head -n 1)
MPATH=$(kubectl get pod manual-pod -n d02-pv-retain -o jsonpath="{.spec.containers[0].volumeMounts[?(@.name==\"$VNAME\")].mountPath}")

if [[ "$PHASE" != "Running" || -z "$VNAME" || "$MPATH" != "/data" ]]; then
  echo "Pod mismatch: phase=$PHASE vol=$VNAME mountPath=$MPATH"
  exit 1
fi

echo "Pod manual-pod validation passed"
exit 0
