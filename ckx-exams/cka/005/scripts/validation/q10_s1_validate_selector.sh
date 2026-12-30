#!/bin/bash
set -e

SEL=$(kubectl get svc payments-svc -n d10-svc-fix -o jsonpath='{.spec.selector.app}')
if [[ "$SEL" != "payments" ]]; then
  echo "Expected selector app=payments, got '$SEL'"
  exit 1
fi

echo "Service selector validation passed"
exit 0
