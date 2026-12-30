#!/bin/bash
set -e
kubectl create namespace q10-node-audit --dry-run=client -o yaml | kubectl apply -f -
mkdir -p /tmp/exam
rm -f /tmp/exam/nodes.txt
echo "Setup completed for Q10 (q10-node-audit)"
