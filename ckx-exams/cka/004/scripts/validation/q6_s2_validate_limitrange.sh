#!/bin/bash
set -e
MIN_CPU=$(kubectl get limitrange team-limits -n q06-quotas -o jsonpath='{.spec.limits[0].min.cpu}')
MIN_MEM=$(kubectl get limitrange team-limits -n q06-quotas -o jsonpath='{.spec.limits[0].min.memory}')
[[ "$MIN_CPU" == "50m" && "$MIN_MEM" == "32Mi" ]] || { echo "Expected min cpu=50m mem=32Mi, got $MIN_CPU/$MIN_MEM"; exit 1; }
echo "LimitRange team-limits verified"
exit 0
