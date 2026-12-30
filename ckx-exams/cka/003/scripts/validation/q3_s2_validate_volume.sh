#!/bin/bash
set -e
V1=$(kubectl get deploy webapp -n q03-sidecar -o jsonpath='{.spec.template.spec.containers[?(@.name=="webapp")].volumeMounts[?(@.mountPath=="/var/log")].name}')
V2=$(kubectl get deploy webapp -n q03-sidecar -o jsonpath='{.spec.template.spec.containers[?(@.name=="log-sidecar")].volumeMounts[?(@.mountPath=="/var/log")].name}')
[[ -n "$V1" && "$V1" == "$V2" ]] || { echo "Containers do not share the same volume at /var/log (webapp='$V1', log-sidecar='$V2')"; exit 1; }
echo "Shared emptyDir volume mount verified"
exit 0
