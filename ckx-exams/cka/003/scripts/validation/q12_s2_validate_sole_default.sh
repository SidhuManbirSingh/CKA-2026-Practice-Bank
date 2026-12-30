#!/bin/bash
set -e
DEFAULTS=$(kubectl get sc -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{"\n"}{end}' | sed '/^$/d')
COUNT=$(echo "$DEFAULTS" | wc -l)
[[ "$COUNT" -eq 1 && "$DEFAULTS" == "q12-local-storage" ]] || { echo "Expected sole default 'q12-local-storage', got: $DEFAULTS"; exit 1; }
echo "Sole default StorageClass verified"
exit 0
