#!/bin/bash
set -e

SC=$(kubectl get pvc delayed-pvc -n d03-sc -o jsonpath='{.spec.storageClassName}')
AM=$(kubectl get pvc delayed-pvc -n d03-sc -o jsonpath='{.spec.accessModes[0]}')
SZ=$(kubectl get pvc delayed-pvc -n d03-sc -o jsonpath='{.spec.resources.requests.storage}')

if [[ "$SC" != "delayed-local" || "$AM" != "ReadWriteOnce" || "$SZ" != "256Mi" ]]; then
  echo "PVC mismatch: sc=$SC am=$AM size=$SZ"
  exit 1
fi

echo "PVC delayed-pvc validation passed"
exit 0
