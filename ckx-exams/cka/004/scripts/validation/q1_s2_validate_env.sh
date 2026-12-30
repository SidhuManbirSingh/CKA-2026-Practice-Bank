#!/bin/bash
set -e
ENV_OUT=$(kubectl exec app -n q01-config -- env)
echo "$ENV_OUT" | grep -q "^APP_MODE=production$" || { echo "APP_MODE env missing"; exit 1; }
echo "$ENV_OUT" | grep -q "^LOG_LEVEL=debug$" || { echo "LOG_LEVEL env missing"; exit 1; }
echo "$ENV_OUT" | grep -q "^DB_USER=admin$" || { echo "DB_USER env missing"; exit 1; }
echo "$ENV_OUT" | grep -q "^DB_PASS=s3cretP@ss$" || { echo "DB_PASS env missing"; exit 1; }
echo "Pod envFrom verified"
exit 0
