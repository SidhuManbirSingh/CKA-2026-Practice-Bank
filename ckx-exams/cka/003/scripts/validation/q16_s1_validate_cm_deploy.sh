#!/bin/bash
set -e
VAL=$(kubectl get cm payments-cfg -n q16-troubleshoot -o jsonpath='{.data.APP_ENV}')
[[ "$VAL" == "prod" ]] || { echo "ConfigMap payments-cfg APP_ENV is '$VAL', expected 'prod'"; exit 1; }
READY=$(kubectl get deploy payments-api -n q16-troubleshoot -o jsonpath='{.status.readyReplicas}')
[[ "$READY" == "2" ]] || { echo "Deployment payments-api readyReplicas is '$READY', expected '2'"; exit 1; }
echo "ConfigMap and Deployment recovered"
exit 0
