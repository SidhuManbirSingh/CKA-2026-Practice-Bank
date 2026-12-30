#!/bin/bash
set -e
kubectl create namespace q03-rollout --dry-run=client -o yaml | kubectl apply -f -
echo "Setup completed for Q3 (q03-rollout)"
