#!/bin/bash
set -e

PARENT=$(kubectl get httproute api-route -n d06-gw-paths -o jsonpath='{.spec.parentRefs[0].name}')
if [[ "$PARENT" != "api-gateway" ]]; then
  echo "Expected parentRef api-gateway, got '$PARENT'"
  exit 1
fi

RULES=$(kubectl get httproute api-route -n d06-gw-paths -o jsonpath='{range .spec.rules[*]}{.matches[0].path.type}:{.matches[0].path.value}:{.backendRefs[0].name}:{.backendRefs[0].port}{"\n"}{end}')

echo "$RULES" | grep -qx "PathPrefix:/v1:v1-svc:80" || {
  echo "Missing PathPrefix /v1 -> v1-svc:80"
  exit 1
}

echo "$RULES" | grep -qx "PathPrefix:/v2:v2-svc:80" || {
  echo "Missing PathPrefix /v2 -> v2-svc:80"
  exit 1
}

echo "HTTPRoute paths validation passed"
exit 0
