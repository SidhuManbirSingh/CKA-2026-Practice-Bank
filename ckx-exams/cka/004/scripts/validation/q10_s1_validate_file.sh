#!/bin/bash
set -e
FILE="/tmp/exam/nodes.txt"
[[ -s "$FILE" ]] || { echo "$FILE missing or empty"; exit 1; }
echo "File /tmp/exam/nodes.txt exists and is non-empty"
exit 0
