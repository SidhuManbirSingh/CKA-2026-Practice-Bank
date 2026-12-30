#!/bin/bash
set -e
PROV=$(kubectl get sc q12-local-storage -o jsonpath='{.provisioner}')
MODE=$(kubectl get sc q12-local-storage -o jsonpath='{.volumeBindingMode}')
[[ "$PROV" == "rancher.io/local-path" ]] || { echo "Provisioner is '$PROV', expected 'rancher.io/local-path'"; exit 1; }
[[ "$MODE" == "WaitForFirstConsumer" ]] || { echo "volumeBindingMode is '$MODE', expected 'WaitForFirstConsumer'"; exit 1; }
echo "StorageClass q12-local-storage spec verified"
exit 0
