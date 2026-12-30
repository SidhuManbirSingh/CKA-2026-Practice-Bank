#!/bin/bash
set -e

RP=$(kubectl get pod log-pod -n d05-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="log-reader")].restartPolicy}')
IMG=$(kubectl get pod log-pod -n d05-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="log-reader")].image}')
MPATH=$(kubectl get pod log-pod -n d05-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="log-reader")].volumeMounts[?(@.name=="shared-logs")].mountPath}')

if [[ "$RP" != "Always" || "$IMG" != "busybox:1.36" || "$MPATH" != "/var/log/app" ]]; then
  echo "Sidecar log-reader mismatch: restartPolicy=$RP image=$IMG mountPath=$MPATH"
  exit 1
fi

echo "Native sidecar log-reader validation passed"
exit 0
