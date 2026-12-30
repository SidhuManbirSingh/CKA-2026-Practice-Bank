#!/bin/bash
set -e

ING=$(kubectl get networkpolicy default-deny-all -n d07-deny -o jsonpath='{.spec.ingress}')
EG=$(kubectl get networkpolicy default-deny-all -n d07-deny -o jsonpath='{.spec.egress}')

if [[ -n "$ING" && "$ING" != "[]" ]]; then
  echo "Expected no ingress allow rules, got '$ING'"
  exit 1
fi

if [[ -n "$EG" && "$EG" != "[]" ]]; then
  echo "Expected no egress allow rules, got '$EG'"
  exit 1
fi

echo "Default-deny empty rules validation passed"
exit 0
