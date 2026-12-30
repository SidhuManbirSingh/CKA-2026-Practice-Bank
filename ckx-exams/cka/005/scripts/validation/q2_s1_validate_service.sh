#!/bin/bash
set -e

kubectl get svc api-svc -n d02-dns >/dev/null 2>&1 || {
  echo "Service api-svc not found in d02-dns"
  exit 1
}

EP=$(kubectl get endpoints api-svc -n d02-dns -o jsonpath='{.subsets[0].addresses[0].ip}')
if [[ -z "$EP" ]]; then
  echo "Service api-svc has no ready endpoints"
  exit 1
fi

echo "Service api-svc validation passed ($EP)"
exit 0
