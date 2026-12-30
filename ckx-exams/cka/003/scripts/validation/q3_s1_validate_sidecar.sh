#!/bin/bash
set -e
IMG=$(kubectl get deploy webapp -n q03-sidecar -o jsonpath='{.spec.template.spec.containers[?(@.name=="log-sidecar")].image}')
CMD=$(kubectl get deploy webapp -n q03-sidecar -o jsonpath='{.spec.template.spec.containers[?(@.name=="log-sidecar")].command}')
ARGS=$(kubectl get deploy webapp -n q03-sidecar -o jsonpath='{.spec.template.spec.containers[?(@.name=="log-sidecar")].args}')
[[ "$IMG" == "busybox:1.36" ]] || { echo "log-sidecar image is '$IMG', expected 'busybox:1.36'"; exit 1; }
if [[ "$CMD $ARGS" != *"/var/log/webapp.log"* ]]; then
  echo "log-sidecar command/args do not reference /var/log/webapp.log"
  exit 1
fi
echo "Sidecar container spec verified"
exit 0
