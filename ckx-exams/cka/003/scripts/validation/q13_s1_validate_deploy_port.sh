#!/bin/bash
set -e
PNUM=$(kubectl get deploy nodeport-deployment -n q13-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports[0].containerPort}')
PNAME=$(kubectl get deploy nodeport-deployment -n q13-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports[0].name}')
PROTO=$(kubectl get deploy nodeport-deployment -n q13-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports[0].protocol}')
[[ "$PNUM" == "80" && "$PNAME" == "http" && "$PROTO" == "TCP" ]] || { echo "Expected port http:80/TCP, got $PNAME:$PNUM/$PROTO"; exit 1; }
echo "Deployment containerPort verified"
exit 0
