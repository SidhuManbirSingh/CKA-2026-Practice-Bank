#!/bin/bash
set -e
READY=$(kubectl get deploy webapp -n q03-sidecar -o jsonpath='{.status.readyReplicas}')
[[ "$READY" == "1" ]] || { echo "Deployment webapp readyReplicas is '$READY', expected '1'"; exit 1; }
kubectl logs deploy/webapp -n q03-sidecar -c log-sidecar --tail=10 | grep -q "webapp running" || { echo "Sidecar logs do not contain 'webapp running'"; exit 1; }
echo "Sidecar log streaming verified"
exit 0
