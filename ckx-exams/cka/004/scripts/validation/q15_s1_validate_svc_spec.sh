#!/bin/bash
set -e
APP=$(kubectl get svc catalog-svc -n q15-svc-debug -o jsonpath='{.spec.selector.app}')
TIER=$(kubectl get svc catalog-svc -n q15-svc-debug -o jsonpath='{.spec.selector.tier}')
TP=$(kubectl get svc catalog-svc -n q15-svc-debug -o jsonpath='{.spec.ports[0].targetPort}')
[[ "$APP" == "catalog" && "$TIER" == "web" ]] || { echo "Selector mismatch: app=$APP tier=$TIER"; exit 1; }
[[ "$TP" == "80" || "$TP" == "http" ]] || { echo "targetPort mismatch: '$TP' (expected 80 or http)"; exit 1; }
echo "Service selector and targetPort fixed"
exit 0
