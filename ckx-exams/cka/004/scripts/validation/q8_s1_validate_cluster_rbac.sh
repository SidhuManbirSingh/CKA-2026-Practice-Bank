#!/bin/bash
set -e
kubectl get sa audit-sa -n q08-cluster-rbac >/dev/null || { echo "SA audit-sa missing"; exit 1; }
kubectl get clusterrole q08-node-viewer >/dev/null || { echo "ClusterRole q08-node-viewer missing"; exit 1; }
kubectl get clusterrolebinding q08-node-viewer-binding >/dev/null || { echo "ClusterRoleBinding q08-node-viewer-binding missing"; exit 1; }
echo "ClusterRole, ClusterRoleBinding, and SA exist"
exit 0
