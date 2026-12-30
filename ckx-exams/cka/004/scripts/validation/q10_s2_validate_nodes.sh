#!/bin/bash
set -e
FILE="/tmp/exam/nodes.txt"
for N in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do
  grep -q "$N" "$FILE" || { echo "Node '$N' missing from $FILE"; exit 1; }
done
grep -q "Ready" "$FILE" || { echo "Node status 'Ready' missing from $FILE"; exit 1; }
echo "All cluster nodes recorded in /tmp/exam/nodes.txt"
exit 0
