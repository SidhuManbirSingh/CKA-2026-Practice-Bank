#!/bin/bash
set -e
PHASE=$(kubectl get pvc mariadb -n q01-mariadb -o jsonpath='{.status.phase}')
VOL=$(kubectl get pvc mariadb -n q01-mariadb -o jsonpath='{.spec.volumeName}')
MODE=$(kubectl get pvc mariadb -n q01-mariadb -o jsonpath='{.spec.accessModes[0]}')
SIZE=$(kubectl get pvc mariadb -n q01-mariadb -o jsonpath='{.spec.resources.requests.storage}')
SC=$(kubectl get pvc mariadb -n q01-mariadb -o jsonpath='{.spec.storageClassName}')
[[ "$PHASE" == "Bound" ]] || { echo "PVC phase is '$PHASE', expected 'Bound'"; exit 1; }
[[ "$VOL" == "q01-mariadb-pv" ]] || { echo "PVC bound to '$VOL', expected 'q01-mariadb-pv'"; exit 1; }
[[ "$MODE" == "ReadWriteOnce" ]] || { echo "Access mode is '$MODE', expected 'ReadWriteOnce'"; exit 1; }
[[ "$SIZE" == "250Mi" ]] || { echo "Size is '$SIZE', expected '250Mi'"; exit 1; }
[[ "$SC" == "manual-mariadb" ]] || { echo "StorageClass is '$SC', expected 'manual-mariadb'"; exit 1; }
echo "PVC mariadb bound to q01-mariadb-pv"
exit 0
