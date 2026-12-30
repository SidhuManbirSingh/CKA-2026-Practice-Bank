#!/bin/bash
set -e
MEM=$(kubectl get deploy buggy-web -n q14-probes-oom -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}')
RPORT=$(kubectl get deploy buggy-web -n q14-probes-oom -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.port}')
LPORT=$(kubectl get deploy buggy-web -n q14-probes-oom -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.httpGet.port}')
[[ "$MEM" != "6Mi" && -n "$MEM" ]] || { echo "Memory limit still too low ($MEM)"; exit 1; }
[[ "$RPORT" == "80" && "$LPORT" == "80" ]] || { echo "Expected probe ports 80, got readiness=$RPORT liveness=$LPORT"; exit 1; }
echo "Memory limit and probe ports fixed"
exit 0
