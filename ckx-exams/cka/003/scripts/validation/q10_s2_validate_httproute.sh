#!/bin/bash
set -e
PARENT=$(kubectl get httproute web-route -n q10-gateway -o jsonpath='{.spec.parentRefs[0].name}')
HOST=$(kubectl get httproute web-route -n q10-gateway -o jsonpath='{.spec.hostnames[0]}')
PATH_VAL=$(kubectl get httproute web-route -n q10-gateway -o jsonpath='{.spec.rules[0].matches[0].path.value}')
BE_NAME=$(kubectl get httproute web-route -n q10-gateway -o jsonpath='{.spec.rules[0].backendRefs[0].name}')
BE_PORT=$(kubectl get httproute web-route -n q10-gateway -o jsonpath='{.spec.rules[0].backendRefs[0].port}')
[[ "$PARENT" == "web-gateway" && "$HOST" == "gateway.web.k8s.local" ]] || { echo "HTTPRoute parent/host mismatch: $PARENT/$HOST"; exit 1; }
[[ "$PATH_VAL" == "/" && "$BE_NAME" == "web-service" && "$BE_PORT" == "80" ]] || { echo "HTTPRoute path/backend mismatch: $PATH_VAL/$BE_NAME:$BE_PORT"; exit 1; }
echo "HTTPRoute web-route verified"
exit 0
