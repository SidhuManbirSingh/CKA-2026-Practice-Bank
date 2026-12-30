#!/bin/bash
set -e
CLAIM=$(kubectl get deploy mariadb -n q01-mariadb -o jsonpath='{.spec.template.spec.volumes[?(@.persistentVolumeClaim)].persistentVolumeClaim.claimName}')
MOUNT=$(kubectl get deploy mariadb -n q01-mariadb -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[0].mountPath}')
[[ "$CLAIM" == "mariadb" ]] || { echo "Deployment claimName is '$CLAIM', expected 'mariadb'"; exit 1; }
[[ "$MOUNT" == "/var/lib/mysql" ]] || { echo "mountPath is '$MOUNT', expected '/var/lib/mysql'"; exit 1; }
echo "Deployment mount verified"
exit 0
