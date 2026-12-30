#!/bin/bash
set -e
HOST=$(kubectl get ingress echo -n q11-ingress -o jsonpath='{.spec.rules[0].host}')
PATH_VAL=$(kubectl get ingress echo -n q11-ingress -o jsonpath='{.spec.rules[0].http.paths[0].path}')
PTYPE=$(kubectl get ingress echo -n q11-ingress -o jsonpath='{.spec.rules[0].http.paths[0].pathType}')
[[ "$HOST" == "example.org" && "$PATH_VAL" == "/echo" && "$PTYPE" == "Prefix" ]] || { echo "Ingress host/path/pathType mismatch: $HOST $PATH_VAL $PTYPE"; exit 1; }
echo "Ingress host and path verified"
exit 0
