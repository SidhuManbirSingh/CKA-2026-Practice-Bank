#!/bin/bash
set -e
NAME=$(kubectl get pod logger -n q02-init-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="log-agent")].name}')
RP=$(kubectl get pod logger -n q02-init-sidecar -o jsonpath='{.spec.initContainers[?(@.name=="log-agent")].restartPolicy}')
[[ "$NAME" == "log-agent" && "$RP" == "Always" ]] || { echo "Expected initContainer log-agent with restartPolicy=Always, got $NAME/$RP"; exit 1; }
echo "Native sidecar initContainer verified"
exit 0
