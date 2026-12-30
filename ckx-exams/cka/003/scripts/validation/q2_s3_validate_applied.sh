#!/bin/bash
set -e
kubectl get deploy argocd-server -n q02-argocd-helm >/dev/null || { echo "Deployment argocd-server not found in q02-argocd-helm"; exit 1; }
kubectl get cm argocd-cm -n q02-argocd-helm >/dev/null || { echo "ConfigMap argocd-cm not found in q02-argocd-helm"; exit 1; }
echo "Rendered manifests applied to q02-argocd-helm"
exit 0
