#!/bin/bash
set -e

CLAIM=$(kubectl get pod app-pod -n d01-pvc -o jsonpath='{range .spec.volumes[*]}{.name}:{.persistentVolumeClaim.claimName}{"\n"}{end}' | grep ':app-data$' | cut -d: -f1 | head -n 1)
if [[ -z "$CLAIM" ]]; then
  echo "Pod app-pod does not reference PVC app-data"
  exit 1
fi

MPATH=$(kubectl get pod app-pod -n d01-pvc -o jsonpath="{.spec.containers[0].volumeMounts[?(@.name==\"$CLAIM\")].mountPath}")
if [[ "$MPATH" != "/usr/share/nginx/html" ]]; then
  echo "Expected mountPath /usr/share/nginx/html, got '$MPATH'"
  exit 1
fi

echo "Pod mount validation passed"
exit 0
