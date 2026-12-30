#!/bin/bash
set -e
kubectl get role pod-manager -n q15-rbac >/dev/null || { echo "Role pod-manager not found in q15-rbac"; exit 1; }
kubectl get rolebinding dev-pod-binding -n q15-rbac >/dev/null || { echo "RoleBinding dev-pod-binding not found in q15-rbac"; exit 1; }
echo "Role and RoleBinding exist"
exit 0
