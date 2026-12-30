#!/bin/bash
set -e

CIP=$(kubectl get svc cache-svc -n d04-sts -o jsonpath='{.spec.clusterIP}')
PORT=$(kubectl get svc cache-svc -n d04-sts -o jsonpath='{.spec.ports[0].port}')
SEL=$(kubectl get svc cache-svc -n d04-sts -o jsonpath='{.spec.selector.app}')

if [[ "$CIP" != "None" || "$PORT" != "6379" || "$SEL" != "cache" ]]; then
  echo "Headless service mismatch: clusterIP=$CIP port=$PORT selector=$SEL"
  exit 1
fi

echo "Headless service cache-svc validation passed"
exit 0
