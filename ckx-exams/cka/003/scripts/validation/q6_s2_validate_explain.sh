#!/bin/bash
set -e
FILE="/tmp/exam/q06-subject.txt"
[[ -s "$FILE" ]] || { echo "$FILE missing or empty"; exit 1; }
grep -qi "subject" "$FILE" || { echo "Missing subject documentation in $FILE"; exit 1; }
grep -qi "organizations" "$FILE" || { echo "Missing organizations field docs in $FILE"; exit 1; }
echo "kubectl explain output verified"
exit 0
