#!/bin/bash
set -e

TYPE=$(kubectl get secret portal-tls -n d04-ingress-tls -o jsonpath='{.type}')
CRT=$(kubectl get secret portal-tls -n d04-ingress-tls -o jsonpath='{.data.tls\.crt}')
KEY=$(kubectl get secret portal-tls -n d04-ingress-tls -o jsonpath='{.data.tls\.key}')

if [[ "$TYPE" != "kubernetes.io/tls" || -z "$CRT" || -z "$KEY" ]]; then
  echo "TLS secret portal-tls invalid (type=$TYPE)"
  exit 1
fi

echo "TLS secret validation passed"
exit 0
