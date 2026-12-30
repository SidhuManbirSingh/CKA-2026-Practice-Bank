#!/bin/bash
set -e

VAL=$(kubectl get priorityclass high-priority-drill -o jsonpath='{.value}')
DEF=$(kubectl get priorityclass high-priority-drill -o jsonpath='{.globalDefault}')

if [[ "$VAL" != "999" ]]; then
  echo "Expected PriorityClass value 999, got '$VAL'"
  exit 1
fi

if [[ "$DEF" == "true" ]]; then
  echo "PriorityClass globalDefault must be false"
  exit 1
fi

echo "PriorityClass high-priority-drill validation passed"
exit 0
