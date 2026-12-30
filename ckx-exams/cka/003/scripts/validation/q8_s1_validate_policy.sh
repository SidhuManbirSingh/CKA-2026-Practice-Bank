#!/bin/bash
set -e
PODSEL=$(kubectl get netpol allow-frontend-to-backend -n q08-netpol -o jsonpath='{.spec.podSelector.matchLabels.app}')
[[ "$PODSEL" == "backend" ]] || { echo "podSelector app is '$PODSEL', expected 'backend'"; exit 1; }
PORT=$(kubectl get netpol allow-frontend-to-backend -n q08-netpol -o jsonpath='{.spec.ingress[0].ports[0].port}')
[[ "$PORT" == "80" ]] || { echo "Ingress port is '$PORT', expected '80'"; exit 1; }
echo "NetworkPolicy target and port verified"
exit 0
