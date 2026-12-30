#!/bin/bash
set -e

P0=$(kubectl get pvc data-cache-0 -n d04-sts -o jsonpath='{.status.phase}')
P1=$(kubectl get pvc data-cache-1 -n d04-sts -o jsonpath='{.status.phase}')

if [[ "$P0" != "Bound" || "$P1" != "Bound" ]]; then
  echo "StatefulSet PVCs not bound: data-cache-0=$P0 data-cache-1=$P1"
  exit 1
fi

echo "StatefulSet PVCs validation passed"
exit 0
