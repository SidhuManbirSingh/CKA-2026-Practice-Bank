#!/bin/bash
set -e
SEL=$(kubectl get netpol default-deny-all -n q13-zero-trust -o jsonpath='{.spec.podSelector}')
PT=$(kubectl get netpol default-deny-all -n q13-zero-trust -o jsonpath='{.spec.policyTypes[*]}')
[[ "$SEL" == "{}" ]] || { echo "default-deny-all podSelector must be {}, got '$SEL'"; exit 1; }
echo "$PT" | grep -q "Ingress" && echo "$PT" | grep -q "Egress" || { echo "policyTypes must include Ingress and Egress, got '$PT'"; exit 1; }
echo "Default-deny NetworkPolicy verified"
exit 0
