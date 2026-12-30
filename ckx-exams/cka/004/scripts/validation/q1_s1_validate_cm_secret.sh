#!/bin/bash
set -e
MODE=$(kubectl get cm app-config -n q01-config -o jsonpath='{.data.APP_MODE}')
LVL=$(kubectl get cm app-config -n q01-config -o jsonpath='{.data.LOG_LEVEL}')
[[ "$MODE" == "production" && "$LVL" == "debug" ]] || { echo "ConfigMap mismatch: $MODE/$LVL"; exit 1; }
DBU=$(kubectl get secret db-creds -n q01-config -o jsonpath='{.data.DB_USER}' | base64 -d)
DBP=$(kubectl get secret db-creds -n q01-config -o jsonpath='{.data.DB_PASS}' | base64 -d)
[[ "$DBU" == "admin" && "$DBP" == "s3cretP@ss" ]] || { echo "Secret db-creds mismatch"; exit 1; }
echo "ConfigMap and Secret verified"
exit 0
