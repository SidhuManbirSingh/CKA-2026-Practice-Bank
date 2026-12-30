#!/bin/bash
set -e
SVC=$(kubectl get sts mysql -n q04-statefulset -o jsonpath='{.spec.serviceName}')
READY=$(kubectl get sts mysql -n q04-statefulset -o jsonpath='{.status.readyReplicas}')
PVCS=$(kubectl get pvc -n q04-statefulset --no-headers | grep -c "Bound" || true)
[[ "$SVC" == "mysql" && "$READY" == "2" ]] || { echo "Expected serviceName=mysql, readyReplicas=2; got $SVC/$READY"; exit 1; }
[[ "$PVCS" -ge 2 ]] || { echo "Expected >=2 Bound PVCs, got $PVCS"; exit 1; }
echo "StatefulSet and Bound PVCs verified"
exit 0
