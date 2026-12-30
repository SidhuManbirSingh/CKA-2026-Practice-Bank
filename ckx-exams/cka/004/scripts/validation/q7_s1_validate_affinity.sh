#!/bin/bash
set -e
NODE_AFF=$(kubectl get deploy web-aff -n q07-affinity -o jsonpath='{.spec.template.spec.affinity.nodeAffinity}')
ANTI_AFF=$(kubectl get deploy web-aff -n q07-affinity -o jsonpath='{.spec.template.spec.affinity.podAntiAffinity}')
echo "$NODE_AFF" | grep -q "disktype-q07" || { echo "Missing nodeAffinity for disktype-q07"; exit 1; }
echo "$ANTI_AFF" | grep -q "kubernetes.io/hostname" || { echo "Missing podAntiAffinity topologyKey kubernetes.io/hostname"; exit 1; }
echo "NodeAffinity and PodAntiAffinity specs verified"
exit 0
