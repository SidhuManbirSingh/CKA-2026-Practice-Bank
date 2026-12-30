#!/bin/bash
set -e

GW_CLASS=$(kubectl get gateway web-gateway -n d05-gateway -o jsonpath='{.spec.gatewayClassName}')
PROTO=$(kubectl get gateway web-gateway -n d05-gateway -o jsonpath='{.spec.listeners[0].protocol}')
PORT=$(kubectl get gateway web-gateway -n d05-gateway -o jsonpath='{.spec.listeners[0].port}')
HOST=$(kubectl get gateway web-gateway -n d05-gateway -o jsonpath='{.spec.listeners[0].hostname}')

if [[ "$GW_CLASS" != "nginx-class" || "$PROTO" != "HTTP" || "$PORT" != "80" || "$HOST" != "app.example.org" ]]; then
  echo "Gateway mismatch: class=$GW_CLASS proto=$PROTO port=$PORT host=$HOST"
  exit 1
fi

echo "Gateway web-gateway validation passed"
exit 0
