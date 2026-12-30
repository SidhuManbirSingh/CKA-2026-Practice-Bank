#!/bin/bash
set -e

PROV=$(kubectl get sc delayed-local -o jsonpath='{.provisioner}')
MODE=$(kubectl get sc delayed-local -o jsonpath='{.volumeBindingMode}')
RP=$(kubectl get sc delayed-local -o jsonpath='{.reclaimPolicy}')
DEF=$(kubectl get sc delayed-local -o jsonpath='{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}')

if [[ "$PROV" != "rancher.io/local-path" || "$MODE" != "WaitForFirstConsumer" || "$RP" != "Retain" ]]; then
  echo "SC mismatch: prov=$PROV mode=$MODE reclaim=$RP"
  exit 1
fi

if [[ "$DEF" == "true" ]]; then
  echo "SC delayed-local must not be marked as default"
  exit 1
fi

echo "StorageClass delayed-local validation passed"
exit 0
