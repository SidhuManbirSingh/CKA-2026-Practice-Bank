#!/bin/bash
set -e
kubectl get sa dev-sa -n q15-rbac >/dev/null || { echo "ServiceAccount dev-sa not found in q15-rbac"; exit 1; }
echo "ServiceAccount dev-sa verified"
exit 0
