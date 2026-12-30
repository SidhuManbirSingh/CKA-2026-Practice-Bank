#!/bin/bash
set -e
SN=$(kubectl get certificate.mock.cert-manager.io app-cert -n q06-crds -o jsonpath='{.spec.secretName}')
CN=$(kubectl get certificate.mock.cert-manager.io app-cert -n q06-crds -o jsonpath='{.spec.commonName}')
[[ "$SN" == "app-cert-tls" && "$CN" == "app.example.local" ]] || { echo "Expected secretName=app-cert-tls, commonName=app.example.local; got $SN / $CN"; exit 1; }
echo "Certificate CR verified"
exit 0
