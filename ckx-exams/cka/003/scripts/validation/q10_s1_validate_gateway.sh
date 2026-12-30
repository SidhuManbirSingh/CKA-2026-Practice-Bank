#!/bin/bash
set -e
GC=$(kubectl get gateway web-gateway -n q10-gateway -o jsonpath='{.spec.gatewayClassName}')
PROTO=$(kubectl get gateway web-gateway -n q10-gateway -o jsonpath='{.spec.listeners[0].protocol}')
PORT=$(kubectl get gateway web-gateway -n q10-gateway -o jsonpath='{.spec.listeners[0].port}')
HOST=$(kubectl get gateway web-gateway -n q10-gateway -o jsonpath='{.spec.listeners[0].hostname}')
TLS=$(kubectl get gateway web-gateway -n q10-gateway -o jsonpath='{.spec.listeners[0].tls.mode}')
CERT=$(kubectl get gateway web-gateway -n q10-gateway -o jsonpath='{.spec.listeners[0].tls.certificateRefs[0].name}')
[[ "$GC" == "q10-nginx-class" && "$PROTO" == "HTTPS" && "$PORT" == "443" ]] || { echo "Gateway class/proto/port mismatch: $GC/$PROTO/$PORT"; exit 1; }
[[ "$HOST" == "gateway.web.k8s.local" && "$TLS" == "Terminate" && "$CERT" == "web-tls" ]] || { echo "Gateway host/tls/cert mismatch: $HOST/$TLS/$CERT"; exit 1; }
echo "Gateway web-gateway verified"
exit 0
