#!/bin/bash
set -e

APP_SEL=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{.spec.podSelector.matchLabels.app}')
PTYPES=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{.spec.policyTypes[*]}')
PROTO=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{.spec.ingress[0].ports[0].protocol}')
PORT=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{.spec.ingress[0].ports[0].port}')

if [[ "$APP_SEL" != "api" || "$PROTO" != "TCP" || "$PORT" != "8080" ]]; then
  echo "NetPol target mismatch: app=$APP_SEL proto=$PROTO port=$PORT"
  exit 1
fi

echo "$PTYPES" | grep -qw "Ingress" || {
  echo "policyTypes missing Ingress ($PTYPES)"
  exit 1
}

echo "NetworkPolicy target and port validation passed"
exit 0
