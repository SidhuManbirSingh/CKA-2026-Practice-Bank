#!/bin/bash
set -e
MIN_AVAIL=$(kubectl get pdb web-pdb -n q06-quotas -o jsonpath='{.spec.minAvailable}')
SEL=$(kubectl get pdb web-pdb -n q06-quotas -o jsonpath='{.spec.selector.matchLabels.app}')
[[ "$MIN_AVAIL" == "1" && "$SEL" == "web-pdb" ]] || { echo "Expected minAvailable=1 selector app=web-pdb, got $MIN_AVAIL/$SEL"; exit 1; }
echo "PodDisruptionBudget web-pdb verified"
exit 0
