#!/bin/bash
set -e
TYPE=$(kubectl get svc nodeport-service -n q13-nodeport -o jsonpath='{.spec.type}')
PORT=$(kubectl get svc nodeport-service -n q13-nodeport -o jsonpath='{.spec.ports[0].port}')
NP=$(kubectl get svc nodeport-service -n q13-nodeport -o jsonpath='{.spec.ports[0].nodePort}')
EPS=$(kubectl get endpoints nodeport-service -n q13-nodeport -o jsonpath='{.subsets[0].addresses[*].ip}' | wc -w)
[[ "$TYPE" == "NodePort" && "$PORT" == "80" && "$NP" == "30080" ]] || { echo "Service mismatch: type=$TYPE port=$PORT nodePort=$NP"; exit 1; }
[[ "$EPS" -ge 2 ]] || { echo "Expected >=2 endpoints, got $EPS"; exit 1; }
echo "NodePort service and endpoints verified"
exit 0
