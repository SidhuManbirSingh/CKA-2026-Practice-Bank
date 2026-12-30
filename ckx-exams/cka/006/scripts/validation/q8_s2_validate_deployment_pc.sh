#!/bin/bash
set -e

PC=$(kubectl get deploy batch-worker -n d08-priority -o jsonpath='{.spec.template.spec.priorityClassName}')
if [[ "$PC" != "high-priority-drill" ]]; then
  echo "Expected priorityClassName high-priority-drill, got '$PC'"
  exit 1
fi

echo "Deployment priorityClassName validation passed"
exit 0
