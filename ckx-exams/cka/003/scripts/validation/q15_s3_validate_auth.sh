#!/bin/bash
set -e
[[ "$(kubectl auth can-i create pods -n q15-rbac --as=system:serviceaccount:q15-rbac:dev-sa)" == "yes" ]] || { echo "Expected dev-sa to create pods"; exit 1; }
[[ "$(kubectl auth can-i list services -n q15-rbac --as=system:serviceaccount:q15-rbac:dev-sa)" == "yes" ]] || { echo "Expected dev-sa to list services"; exit 1; }
[[ "$(kubectl auth can-i delete services -n q15-rbac --as=system:serviceaccount:q15-rbac:dev-sa)" == "no" ]] || { echo "dev-sa must NOT delete services"; exit 1; }
[[ "$(kubectl auth can-i list pods -n default --as=system:serviceaccount:q15-rbac:dev-sa)" == "no" ]] || { echo "dev-sa must NOT list pods in default"; exit 1; }
echo "RBAC permissions verified"
exit 0
