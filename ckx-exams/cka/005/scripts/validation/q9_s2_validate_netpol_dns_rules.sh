#!/bin/bash
set -e

NS_NAME=$(kubectl get networkpolicy allow-dns-egress -n d09-netpol-dns -o jsonpath='{.spec.egress[0].to[0].namespaceSelector.matchLabels.kubernetes\.io/metadata\.name}')
POD_APP=$(kubectl get networkpolicy allow-dns-egress -n d09-netpol-dns -o jsonpath='{.spec.egress[0].to[0].podSelector.matchLabels.k8s-app}')
PORTS=$(kubectl get networkpolicy allow-dns-egress -n d09-netpol-dns -o jsonpath='{range .spec.egress[0].ports[*]}{.protocol}:{.port}{"\n"}{end}')

if [[ "$NS_NAME" != "kube-system" || "$POD_APP" != "kube-dns" ]]; then
  echo "Expected kube-system AND k8s-app=kube-dns in single peer, got ns='$NS_NAME' pod='$POD_APP'"
  exit 1
fi

echo "$PORTS" | grep -qx "UDP:53" || {
  echo "Missing UDP:53 egress port"
  exit 1
}

echo "$PORTS" | grep -qx "TCP:53" || {
  echo "Missing TCP:53 egress port"
  exit 1
}

echo "NetworkPolicy DNS egress rules validation passed"
exit 0
