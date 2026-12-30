#!/bin/bash
set -e
PC=$(kubectl get deploy busybox-logger -n q07-priority -o jsonpath='{.spec.template.spec.priorityClassName}')
READY=$(kubectl get deploy busybox-logger -n q07-priority -o jsonpath='{.status.readyReplicas}')
[[ "$PC" == "q07-high-priority" ]] || { echo "Deployment priorityClassName is '$PC', expected 'q07-high-priority'"; exit 1; }
[[ "$READY" == "1" ]] || { echo "Deployment readyReplicas is '$READY', expected '1'"; exit 1; }
echo "Deployment patched and running with q07-high-priority"
exit 0
