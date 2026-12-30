#!/bin/bash
set -e

PORT_NAME=$(kubectl get deploy catalog -n d01-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports[0].name}')
PORT_NUM=$(kubectl get deploy catalog -n d01-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports[0].containerPort}')
PORT_PROTO=$(kubectl get deploy catalog -n d01-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports[0].protocol}')

if [[ "$PORT_NAME" != "http" || "$PORT_NUM" != "80" ]]; then
  echo "Expected named container port http:80, got '$PORT_NAME:$PORT_NUM'"
  exit 1
fi

if [[ -n "$PORT_PROTO" && "$PORT_PROTO" != "TCP" ]]; then
  echo "Expected protocol TCP, got '$PORT_PROTO'"
  exit 1
fi

echo "Deployment catalog port validation passed"
exit 0
