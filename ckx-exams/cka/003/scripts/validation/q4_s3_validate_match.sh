#!/bin/bash
set -e
INIT_RES=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources}')
MAIN_RES=$(kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.containers[0].resources}')
[[ -n "$MAIN_RES" && "$INIT_RES" == "$MAIN_RES" ]] || { echo "Resources do not match! init=$INIT_RES main=$MAIN_RES"; exit 1; }
echo "InitContainer and main container resources match exactly"
exit 0
