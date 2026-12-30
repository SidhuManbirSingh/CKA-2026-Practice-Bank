#!/bin/bash
set -e
M1=$(kubectl get pod log-processor -n q16-multicontainer-debug -o jsonpath='{.spec.containers[?(@.name=="writer")].volumeMounts[0].mountPath}')
M2=$(kubectl get pod log-processor -n q16-multicontainer-debug -o jsonpath='{.spec.containers[?(@.name=="reader")].volumeMounts[0].mountPath}')
[[ "$M1" == "/var/log/app" && "$M2" == "/var/log/app" ]] || { echo "Mount path mismatch: writer=$M1 reader=$M2"; exit 1; }
CMD=$(kubectl get pod log-processor -n q16-multicontainer-debug -o jsonpath='{.spec.containers[?(@.name=="reader")].command}')
[[ "$CMD" == *"/var/log/app/events.log"* ]] || { echo "Reader command does not tail /var/log/app/events.log"; exit 1; }
echo "Shared emptyDir mount and reader command fixed"
exit 0
