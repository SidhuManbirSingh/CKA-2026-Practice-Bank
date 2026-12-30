#!/bin/bash
set -e
JSON=$(kubectl get ingress app-ingress -n q11-multi-ingress -o json)
echo "$JSON" | grep -q '"name": "web-service"' || { echo "Backend web-service missing"; exit 1; }
echo "$JSON" | grep -q '"name": "api-service"' || { echo "Backend api-service missing"; exit 1; }
echo "$JSON" | grep -q '"number": 8080' || { echo "Port 8080 missing for api-service"; exit 1; }
echo "Multi-path Ingress backends verified"
exit 0
