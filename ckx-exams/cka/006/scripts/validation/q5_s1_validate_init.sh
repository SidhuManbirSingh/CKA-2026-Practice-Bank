#!/bin/bash
set -e

IMG=$(kubectl get pod log-pod -n d05-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="init-setup")].image}')
MPATH=$(kubectl get pod log-pod -n d05-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="init-setup")].volumeMounts[?(@.name=="shared-logs")].mountPath}')

if [[ "$IMG" != "busybox:1.36" || "$MPATH" != "/var/log/app" ]]; then
  echo "init-setup mismatch: image=$IMG mountPath=$MPATH"
  exit 1
fi

echo "Init container init-setup validation passed"
exit 0
