#!/bin/bash
set -e

PATH_VAL=$(kubectl get ingress echo-ingress -n d03-ingress -o jsonpath='{.spec.rules[0].http.paths[0].path}')
PATH_TYPE=$(kubectl get ingress echo-ingress -n d03-ingress -o jsonpath='{.spec.rules[0].http.paths[0].pathType}')
SVC=$(kubectl get ingress echo-ingress -n d03-ingress -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}')
PORT=$(kubectl get ingress echo-ingress -n d03-ingress -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.port.number}')

if [[ "$PATH_VAL" != "/echo" || "$PATH_TYPE" != "Prefix" || "$SVC" != "echo-svc" || "$PORT" != "8080" ]]; then
  echo "Ingress backend mismatch: path=$PATH_VAL type=$PATH_TYPE svc=$SVC port=$PORT"
  exit 1
fi

echo "Ingress backend validation passed"
exit 0
