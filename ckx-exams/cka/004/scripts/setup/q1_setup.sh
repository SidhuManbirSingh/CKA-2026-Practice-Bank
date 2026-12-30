#!/bin/bash
set -e
kubectl create namespace q01-config --dry-run=client -o yaml | kubectl apply -f -
echo "Setup completed for Q1 (q01-config)"
