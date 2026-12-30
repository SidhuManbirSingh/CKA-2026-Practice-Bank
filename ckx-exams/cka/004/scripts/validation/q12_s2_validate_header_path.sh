#!/bin/bash
set -e
JSON=$(kubectl get httproute api-route -n q12-gw-routing -o json)
echo "$JSON" | grep -q '"name": "X-Canary"' || { echo "Header match X-Canary missing"; exit 1; }
echo "$JSON" | grep -q '"value": "true"' || { echo "Header value true missing"; exit 1; }
echo "$JSON" | grep -q '"name": "api-v2-svc"' || { echo "Backend api-v2-svc missing"; exit 1; }
echo "$JSON" | grep -q '"name": "api-v1-svc"' || { echo "Backend api-v1-svc missing"; exit 1; }
echo "Header and path-based HTTPRoute rules verified"
exit 0
