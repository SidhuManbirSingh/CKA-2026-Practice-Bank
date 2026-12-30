#!/bin/bash
set -e

OUT=$(kubectl get ingress portal-ingress -n d04-ingress-tls -o jsonpath='{range .spec.rules[0].http.paths[*]}{.path}:{.pathType}:{.backend.service.name}:{.backend.service.port.number}{"\n"}{end}')

echo "$OUT" | grep -qx "/web:Prefix:web-svc:80" || {
  echo "Missing /web Prefix -> web-svc:80 in portal-ingress"
  exit 1
}

echo "$OUT" | grep -qx "/api:Prefix:api-svc:8080" || {
  echo "Missing /api Prefix -> api-svc:8080 in portal-ingress"
  exit 1
}

echo "Ingress multi-path validation passed"
exit 0
