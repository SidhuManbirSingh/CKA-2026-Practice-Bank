#!/bin/bash
set -e

CLASS=$(kubectl get ingress portal-ingress -n d04-ingress-tls -o jsonpath='{.spec.ingressClassName}')
TLS_HOST=$(kubectl get ingress portal-ingress -n d04-ingress-tls -o jsonpath='{.spec.tls[0].hosts[0]}')
TLS_SECRET=$(kubectl get ingress portal-ingress -n d04-ingress-tls -o jsonpath='{.spec.tls[0].secretName}')

if [[ "$CLASS" != "nginx" || "$TLS_HOST" != "portal.example.org" || "$TLS_SECRET" != "portal-tls" ]]; then
  echo "Ingress TLS mismatch: class=$CLASS host=$TLS_HOST secret=$TLS_SECRET"
  exit 1
fi

echo "Ingress TLS validation passed"
exit 0
