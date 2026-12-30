#!/bin/bash
set -e
VAL=$(kubectl get priorityclass q07-high-priority -o jsonpath='{.value}')
DEF=$(kubectl get priorityclass q07-high-priority -o jsonpath='{.globalDefault}')
[[ "$VAL" == "999" ]] || { echo "PriorityClass value is '$VAL', expected '999'"; exit 1; }
[[ "$DEF" == "false" || -z "$DEF" ]] || { echo "globalDefault must be false"; exit 1; }
echo "PriorityClass q07-high-priority verified"
exit 0
