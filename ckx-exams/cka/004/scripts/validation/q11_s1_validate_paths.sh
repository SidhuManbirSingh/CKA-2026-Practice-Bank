#!/bin/bash
set -e
PATHS=$(kubectl get ingress app-ingress -n q11-multi-ingress -o jsonpath='{.spec.rules[0].http.paths[*].path}')
echo "$PATHS" | grep -qw "/" || { echo "Path / missing in Ingress app-ingress"; exit 1; }
echo "$PATHS" | grep -qw "/api" || { echo "Path /api missing in Ingress app-ingress"; exit 1; }
echo "Multi-path rules verified"
exit 0
