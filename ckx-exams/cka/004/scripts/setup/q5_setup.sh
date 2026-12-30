#!/bin/bash
set -e
kubectl create namespace q05-jobs --dry-run=client -o yaml | kubectl apply -f -
echo "Setup completed for Q5 (q05-jobs)"
