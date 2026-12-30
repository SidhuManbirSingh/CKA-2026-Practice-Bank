#!/bin/bash
set -e
[[ "$(kubectl auth can-i get nodes --as=system:serviceaccount:q08-cluster-rbac:audit-sa)" == "yes" ]] || { echo "audit-sa must get nodes"; exit 1; }
[[ "$(kubectl auth can-i list nodes --as=system:serviceaccount:q08-cluster-rbac:audit-sa)" == "yes" ]] || { echo "audit-sa must list nodes"; exit 1; }
[[ "$(kubectl auth can-i delete nodes --as=system:serviceaccount:q08-cluster-rbac:audit-sa)" == "no" ]] || { echo "audit-sa must NOT delete nodes"; exit 1; }
[[ "$(kubectl auth can-i get secrets -n default --as=system:serviceaccount:q08-cluster-rbac:audit-sa)" == "no" ]] || { echo "audit-sa must NOT read secrets"; exit 1; }
echo "Cluster RBAC auth can-i checks verified"
exit 0
