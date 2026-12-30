#!/bin/bash
set -e
CONF=$(kubectl get cm nginx-config -n q14-tls -o jsonpath='{.data.nginx\.conf}')
echo "$CONF" | grep -q "TLSv1.3" || { echo "ConfigMap missing TLSv1.3"; exit 1; }
if echo "$CONF" | grep -q "TLSv1.2"; then
  echo "ConfigMap still contains TLSv1.2"
  exit 1
fi
echo "ConfigMap updated to TLSv1.3 only"
exit 0
