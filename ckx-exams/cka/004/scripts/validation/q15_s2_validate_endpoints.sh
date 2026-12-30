#!/bin/bash
set -e
EPS=$(kubectl get endpointslices -n q15-svc-debug -l kubernetes.io/service-name=catalog-svc -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' | sed '/^$/d' | wc -l)
[[ "$EPS" -ge 2 ]] || { echo "Expected >=2 ready EndpointSlice entries, got $EPS"; exit 1; }
echo "EndpointSlices populated ($EPS addresses)"
exit 0
