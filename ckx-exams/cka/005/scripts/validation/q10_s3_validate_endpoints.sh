#!/bin/bash
set -e

EP_COUNT=$(kubectl get endpoints payments-svc -n d10-svc-fix -o jsonpath='{range .subsets[0].addresses[*]}{.ip}{"\n"}{end}' | grep -cE '^[0-9]')
if [[ "$EP_COUNT" -ne 2 ]]; then
  echo "Expected 2 ready endpoints, got $EP_COUNT"
  exit 1
fi

echo "Service endpoints validation passed ($EP_COUNT endpoints)"
exit 0
