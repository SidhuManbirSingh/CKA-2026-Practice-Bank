#!/bin/bash
set -e
VAL=$(kubectl exec app -n q01-config -- cat /etc/config/APP_MODE)
[[ "$VAL" == "production" ]] || { echo "Mounted /etc/config/APP_MODE is '$VAL', expected 'production'"; exit 1; }
echo "ConfigMap volume mount verified"
exit 0
