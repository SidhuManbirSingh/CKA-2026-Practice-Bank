#!/bin/bash
set -e
READY=$(kubectl get deploy mariadb -n q01-mariadb -o jsonpath='{.status.readyReplicas}')
[[ "$READY" == "1" ]] || { echo "Deployment readyReplicas is '$READY', expected '1'"; exit 1; }
echo "Deployment mariadb is ready"
exit 0
