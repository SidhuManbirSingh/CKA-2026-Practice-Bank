#!/bin/bash
set -e
FILE="/tmp/exam/q02-argocd-manifest.yaml"
[[ -s "$FILE" ]] || { echo "Manifest file $FILE missing or empty"; exit 1; }
grep -q "kind: Deployment" "$FILE" || { echo "Missing Deployment in $FILE"; exit 1; }
grep -q "namespace: q02-argocd-helm" "$FILE" || { echo "Missing namespace q02-argocd-helm in $FILE"; exit 1; }
echo "Rendered manifest file valid"
exit 0
