#!/bin/bash
set -e
READY=$(kubectl get deploy nginx-static -n q14-tls -o jsonpath='{.status.readyReplicas}')
[[ "$READY" == "1" ]] || { echo "Deployment readyReplicas is '$READY', expected '1'"; exit 1; }
CONF=$(kubectl exec deploy/nginx-static -n q14-tls -- cat /etc/nginx/nginx.conf)
echo "$CONF" | grep -q "TLSv1.3" || { echo "Running pod config missing TLSv1.3 (did you rollout restart?)"; exit 1; }
if echo "$CONF" | grep -q "TLSv1.2"; then
  echo "Running pod still serves TLSv1.2 (rollout restart required)"
  exit 1
fi
echo "Running pod reloaded TLSv1.3-only config"
exit 0
