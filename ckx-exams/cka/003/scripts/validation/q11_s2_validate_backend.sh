#!/bin/bash
set -e
SVC=$(kubectl get ingress echo -n q11-ingress -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}')
PORT=$(kubectl get ingress echo -n q11-ingress -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.port.number}')
[[ "$SVC" == "echo-service" && "$PORT" == "8080" ]] || { echo "Ingress backend mismatch: $SVC:$PORT"; exit 1; }
echo "Ingress backend verified"
exit 0
