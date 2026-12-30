#!/bin/bash
set -e

CLASS=$(kubectl get ingress echo-ingress -n d03-ingress -o jsonpath='{.spec.ingressClassName}')
HOST=$(kubectl get ingress echo-ingress -n d03-ingress -o jsonpath='{.spec.rules[0].host}')

if [[ "$CLASS" != "nginx" || "$HOST" != "echo.example.org" ]]; then
  echo "Ingress mismatch: class=$CLASS host=$HOST"
  exit 1
fi

echo "Ingress host and class validation passed"
exit 0
