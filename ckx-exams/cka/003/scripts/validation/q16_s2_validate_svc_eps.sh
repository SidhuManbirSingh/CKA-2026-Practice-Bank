#!/bin/bash
set -e
SEL=$(kubectl get svc payments-svc -n q16-troubleshoot -o jsonpath='{.spec.selector.app}')
[[ "$SEL" == "payments-api" ]] || { echo "Service selector app is '$SEL', expected 'payments-api'"; exit 1; }
EPS=$(kubectl get endpoints payments-svc -n q16-troubleshoot -o jsonpath='{.subsets[0].addresses[*].ip}' | wc -w)
[[ "$EPS" -ge 2 ]] || { echo "Expected >=2 endpoints on payments-svc, got $EPS"; exit 1; }
echo "Service selector and endpoints verified"
exit 0
