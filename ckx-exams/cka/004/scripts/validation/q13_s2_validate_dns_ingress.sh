#!/bin/bash
set -e
DNS_JSON=$(kubectl get netpol allow-dns-egress -n q13-zero-trust -o json)
echo "$DNS_JSON" | grep -q '"port": 53' || { echo "allow-dns-egress missing port 53"; exit 1; }
echo "$DNS_JSON" | grep -q '"protocol": "UDP"' || { echo "allow-dns-egress missing UDP"; exit 1; }
echo "$DNS_JSON" | grep -q '"k8s-app": "kube-dns"' || { echo "allow-dns-egress missing k8s-app=kube-dns selector"; exit 1; }
ING_JSON=$(kubectl get netpol allow-frontend-backend -n q13-zero-trust -o json)
echo "$ING_JSON" | grep -q '"role": "frontend"' || { echo "allow-frontend-backend missing role=frontend"; exit 1; }
echo "$ING_JSON" | grep -q '"port": 80' || { echo "allow-frontend-backend missing port 80"; exit 1; }
echo "CoreDNS egress and frontend->backend ingress policies verified"
exit 0
