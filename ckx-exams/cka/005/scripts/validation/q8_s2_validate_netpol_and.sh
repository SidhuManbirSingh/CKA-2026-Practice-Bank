#!/bin/bash
set -e

# Must have exactly ONE from entry containing BOTH namespaceSelector and podSelector (AND logic, not OR)
COUNT=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{range .spec.ingress[0].from[*]}{"X\n"}{end}' | grep -c '^X$')
if [[ "$COUNT" != "1" ]]; then
  echo "Expected exactly 1 'from' peer (AND logic), got $COUNT"
  exit 1
fi

NS_ROLE=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{.spec.ingress[0].from[0].namespaceSelector.matchLabels.role}')
POD_TIER=$(kubectl get networkpolicy allow-trusted-frontend -n d08-netpol-and -o jsonpath='{.spec.ingress[0].from[0].podSelector.matchLabels.tier}')

if [[ "$NS_ROLE" != "trusted" || "$POD_TIER" != "frontend" ]]; then
  echo "Expected role=trusted AND tier=frontend in same peer, got role='$NS_ROLE' tier='$POD_TIER'"
  exit 1
fi

echo "NetworkPolicy AND selector validation passed"
exit 0
