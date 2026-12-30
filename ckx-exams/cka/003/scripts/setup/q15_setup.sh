#!/bin/bash
set -e

kubectl create namespace q15-rbac --dry-run=client -o yaml | kubectl apply -f -

echo "Setup completed for Q15 (q15-rbac)"
