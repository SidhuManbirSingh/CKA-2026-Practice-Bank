#!/bin/bash
set -e
CPU=$(kubectl get resourcequota team-quota -n q06-quotas -o jsonpath='{.spec.hard.requests\.cpu}')
MEM=$(kubectl get resourcequota team-quota -n q06-quotas -o jsonpath='{.spec.hard.requests\.memory}')
[[ "$CPU" == "2" && "$MEM" == "2Gi" ]] || { echo "Expected requests.cpu=2, requests.memory=2Gi; got $CPU/$MEM"; exit 1; }
echo "ResourceQuota team-quota verified"
exit 0
