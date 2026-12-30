#!/bin/bash
set -e
CIP=$(kubectl get svc mysql -n q04-statefulset -o jsonpath='{.spec.clusterIP}')
PORT=$(kubectl get svc mysql -n q04-statefulset -o jsonpath='{.spec.ports[0].port}')
[[ "$CIP" == "None" && "$PORT" == "3306" ]] || { echo "Expected Headless Service (clusterIP=None, port=3306), got $CIP:$PORT"; exit 1; }
echo "Headless service mysql verified"
exit 0
