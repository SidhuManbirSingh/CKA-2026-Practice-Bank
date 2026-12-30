#!/bin/bash
set -e
PARENT=$(kubectl get httproute api-route -n q12-gw-routing -o jsonpath='{.spec.parentRefs[0].name}')
HOST=$(kubectl get httproute api-route -n q12-gw-routing -o jsonpath='{.spec.hostnames[0]}')
[[ "$PARENT" == "api-gateway" && "$HOST" == "api.local" ]] || { echo "Expected parent=api-gateway host=api.local, got $PARENT/$HOST"; exit 1; }
echo "HTTPRoute parentRef and hostname verified"
exit 0
