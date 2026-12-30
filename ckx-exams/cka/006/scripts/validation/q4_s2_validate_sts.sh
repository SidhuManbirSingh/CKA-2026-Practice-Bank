#!/bin/bash
set -e

SNAME=$(kubectl get sts cache -n d04-sts -o jsonpath='{.spec.serviceName}')
READY=$(kubectl get sts cache -n d04-sts -o jsonpath='{.status.readyReplicas}')
IMG=$(kubectl get sts cache -n d04-sts -o jsonpath='{.spec.template.spec.containers[0].image}')

if [[ "$SNAME" != "cache-svc" || "$READY" != "2" || "$IMG" != "nginx:1.27-alpine" ]]; then
  echo "StatefulSet mismatch: serviceName=$SNAME ready=$READY image=$IMG"
  exit 1
fi

echo "StatefulSet cache validation passed"
exit 0
