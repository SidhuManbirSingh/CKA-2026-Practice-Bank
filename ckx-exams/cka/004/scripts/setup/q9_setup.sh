#!/bin/bash
set -e
kubectl create namespace q09-pv-retain --dry-run=client -o yaml | kubectl apply -f -
echo "Setup completed for Q9 (q09-pv-retain)"
