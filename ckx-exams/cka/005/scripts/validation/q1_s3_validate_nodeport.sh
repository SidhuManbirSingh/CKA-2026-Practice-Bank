#!/bin/bash
set -e

TYPE=$(kubectl get svc catalog-nodeport -n d01-nodeport -o jsonpath='{.spec.type}')
PORT=$(kubectl get svc catalog-nodeport -n d01-nodeport -o jsonpath='{.spec.ports[0].port}')
TPORT=$(kubectl get svc catalog-nodeport -n d01-nodeport -o jsonpath='{.spec.ports[0].targetPort}')
NPORT=$(kubectl get svc catalog-nodeport -n d01-nodeport -o jsonpath='{.spec.ports[0].nodePort}')
SEL=$(kubectl get svc catalog-nodeport -n d01-nodeport -o jsonpath='{.spec.selector.app}')

if [[ "$TYPE" != "NodePort" || "$PORT" != "80" || "$TPORT" != "http" || "$NPORT" != "30080" || "$SEL" != "catalog" ]]; then
  echo "NodePort mismatch: type=$TYPE port=$PORT targetPort=$TPORT nodePort=$NPORT selector=$SEL"
  exit 1
fi

echo "Service catalog-nodeport validation passed"
exit 0
