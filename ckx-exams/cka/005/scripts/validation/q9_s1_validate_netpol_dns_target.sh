#!/bin/bash
set -e

APP_SEL=$(kubectl get networkpolicy allow-dns-egress -n d09-netpol-dns -o jsonpath='{.spec.podSelector.matchLabels.app}')
PTYPES=$(kubectl get networkpolicy allow-dns-egress -n d09-netpol-dns -o jsonpath='{.spec.policyTypes[*]}')

if [[ "$APP_SEL" != "worker" ]]; then
  echo "Expected podSelector app=worker, got '$APP_SEL'"
  exit 1
fi

echo "$PTYPES" | grep -qw "Egress" || {
  echo "policyTypes missing Egress ($PTYPES)"
  exit 1
}

echo "NetworkPolicy DNS target validation passed"
exit 0
