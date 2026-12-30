#!/bin/bash
set -e
WORKER=$(cat /tmp/exam/q09-worker-node.txt)
PHASE=$(kubectl get pod tolerant-pod -n q09-taints -o jsonpath='{.status.phase}')
NODE=$(kubectl get pod tolerant-pod -n q09-taints -o jsonpath='{.spec.nodeName}')
TOL=$(kubectl get pod tolerant-pod -n q09-taints -o jsonpath='{.spec.tolerations}')
[[ "$PHASE" == "Running" ]] || { echo "Pod phase is '$PHASE', expected 'Running'"; exit 1; }
[[ "$NODE" == "$WORKER" ]] || { echo "Pod scheduled on '$NODE', expected '$WORKER'"; exit 1; }
echo "$TOL" | grep -q "permission-q09" || { echo "Toleration missing permission-q09"; exit 1; }
echo "Pod scheduled with matching toleration on $WORKER"
exit 0
