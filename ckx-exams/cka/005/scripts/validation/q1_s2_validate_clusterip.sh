#!/bin/bash
set -e

TYPE=$(kubectl get svc catalog-internal -n d01-nodeport -o jsonpath='{.spec.type}')
PORT=$(kubectl get svc catalog-internal -n d01-nodeport -o jsonpath='{.spec.ports[0].port}')
TPORT=$(kubectl get svc catalog-internal -n d01-nodeport -o jsonpath='{.spec.ports[0].targetPort}')
SEL=$(kubectl get svc catalog-internal -n d01-nodeport -o jsonpath='{.spec.selector.app}')

if [[ "$TYPE" != "ClusterIP" || "$PORT" != "80" || "$TPORT" != "http" || "$SEL" != "catalog" ]]; then
  echo "ClusterIP mismatch: type=$TYPE port=$PORT targetPort=$TPORT selector=$SEL"
  exit 1
fi

echo "Service catalog-internal validation passed"
exit 0
