#!/bin/bash
set -e

FILTERS=$(kubectl get httproute api-route -n d06-gw-paths -o jsonpath='{range .spec.rules[*]}{.matches[0].path.value}:{.filters[0].type}:{.filters[0].urlRewrite.path.type}:{.filters[0].urlRewrite.path.replacePrefixMatch}{"\n"}{end}')

echo "$FILTERS" | grep -qx "/v1:URLRewrite:ReplacePrefixMatch:/" || {
  echo "Missing URLRewrite ReplacePrefixMatch / on /v1 rule"
  exit 1
}

echo "$FILTERS" | grep -qx "/v2:URLRewrite:ReplacePrefixMatch:/" || {
  echo "Missing URLRewrite ReplacePrefixMatch / on /v2 rule"
  exit 1
}

echo "HTTPRoute URLRewrite validation passed"
exit 0
