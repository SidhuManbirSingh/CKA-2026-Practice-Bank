#!/bin/bash
set -e
FILE="/tmp/exam/q02-argocd-manifest.yaml"
[[ -f "$FILE" ]] || { echo "Manifest file $FILE missing"; exit 1; }
if grep -q "kind: CustomResourceDefinition" "$FILE"; then
  echo "Manifest must NOT contain CustomResourceDefinition (crds.install=false)"
  exit 1
fi
echo "Confirmed CRDs excluded from rendered manifest"
exit 0
