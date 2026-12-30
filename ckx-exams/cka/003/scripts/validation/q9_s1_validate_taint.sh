#!/bin/bash
set -e
WORKER=$(cat /tmp/exam/q09-worker-node.txt)
TAINTS=$(kubectl get node "$WORKER" -o jsonpath='{.spec.taints[*]}')
echo "$TAINTS" | grep -q '"key":"permission-q09"' || { echo "Taint key permission-q09 missing on $WORKER"; exit 1; }
echo "$TAINTS" | grep -q '"value":"granted"' || { echo "Taint value granted missing on $WORKER"; exit 1; }
echo "$TAINTS" | grep -q '"effect":"NoSchedule"' || { echo "Taint effect NoSchedule missing on $WORKER"; exit 1; }
echo "Node taint verified on $WORKER"
exit 0
