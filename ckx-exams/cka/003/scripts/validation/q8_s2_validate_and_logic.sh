#!/bin/bash
set -e
FROM_COUNT=$(kubectl get netpol allow-frontend-to-backend -n q08-netpol -o jsonpath='{range .spec.ingress[0].from[*]}x{end}' | wc -c)
NS_VAL=$(kubectl get netpol allow-frontend-to-backend -n q08-netpol -o jsonpath='{.spec.ingress[0].from[0].namespaceSelector.matchLabels.kubernetes\.io/metadata\.name}')
POD_VAL=$(kubectl get netpol allow-frontend-to-backend -n q08-netpol -o jsonpath='{.spec.ingress[0].from[0].podSelector.matchLabels.app}')
[[ "$FROM_COUNT" -eq 1 ]] || { echo "Expected single combined 'from' entry (AND logic), got $FROM_COUNT"; exit 1; }
[[ "$NS_VAL" == "q08-netpol-frontend" ]] || { echo "namespaceSelector is '$NS_VAL', expected 'q08-netpol-frontend'"; exit 1; }
[[ "$POD_VAL" == "frontend" ]] || { echo "podSelector is '$POD_VAL', expected 'frontend'"; exit 1; }
echo "NetworkPolicy AND logic verified"
exit 0
