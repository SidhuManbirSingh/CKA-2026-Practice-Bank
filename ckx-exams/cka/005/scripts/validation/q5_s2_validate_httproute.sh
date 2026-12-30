#!/bin/bash
set -e

PARENT=$(kubectl get httproute web-route -n d05-gateway -o jsonpath='{.spec.parentRefs[0].name}')
HOST=$(kubectl get httproute web-route -n d05-gateway -o jsonpath='{.spec.hostnames[0]}')
PTYPE=$(kubectl get httproute web-route -n d05-gateway -o jsonpath='{.spec.rules[0].matches[0].path.type}')
PVAL=$(kubectl get httproute web-route -n d05-gateway -o jsonpath='{.spec.rules[0].matches[0].path.value}')
BSVC=$(kubectl get httproute web-route -n d05-gateway -o jsonpath='{.spec.rules[0].backendRefs[0].name}')
BPORT=$(kubectl get httproute web-route -n d05-gateway -o jsonpath='{.spec.rules[0].backendRefs[0].port}')

if [[ "$PARENT" != "web-gateway" || "$HOST" != "app.example.org" || "$PTYPE" != "PathPrefix" || "$PVAL" != "/" || "$BSVC" != "web-svc" || "$BPORT" != "80" ]]; then
  echo "HTTPRoute mismatch: parent=$PARENT host=$HOST match=$PTYPE:$PVAL backend=$BSVC:$BPORT"
  exit 1
fi

echo "HTTPRoute web-route validation passed"
exit 0
