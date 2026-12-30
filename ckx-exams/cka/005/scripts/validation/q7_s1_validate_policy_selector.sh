#!/bin/bash
set -e

SEL=$(kubectl get networkpolicy default-deny-all -n d07-deny -o jsonpath='{.spec.podSelector}')
PTYPES=$(kubectl get networkpolicy default-deny-all -n d07-deny -o jsonpath='{.spec.policyTypes[*]}')

if [[ "$SEL" != "{}" ]]; then
  echo "Expected empty podSelector '{}', got '$SEL'"
  exit 1
fi

echo "$PTYPES" | grep -qw "Ingress" || {
  echo "policyTypes missing Ingress ($PTYPES)"
  exit 1
}

echo "$PTYPES" | grep -qw "Egress" || {
  echo "policyTypes missing Egress ($PTYPES)"
  exit 1
}

echo "Default-deny selector and policyTypes validation passed"
exit 0
