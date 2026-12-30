#!/bin/bash
set -e
IR_CPU=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources.requests.cpu}')
IR_MEM=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources.requests.memory}')
IL_CPU=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources.limits.cpu}')
IL_MEM=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources.limits.memory}')
[[ -n "$IR_CPU" && -n "$IR_MEM" && -n "$IL_CPU" && -n "$IL_MEM" ]] || { echo "InitContainer missing CPU/memory requests or limits"; exit 1; }
echo "InitContainer resources configured"
exit 0
