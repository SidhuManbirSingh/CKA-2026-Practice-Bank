#!/bin/bash
set -e

TPORT=$(kubectl get svc payments-svc -n d10-svc-fix -o jsonpath='{.spec.ports[0].targetPort}')
if [[ "$TPORT" != "80" ]]; then
  echo "Expected targetPort 80, got '$TPORT'"
  exit 1
fi

echo "Service targetPort validation passed"
exit 0
