#!/bin/bash
set -e
FILE="/tmp/exam/q06-crds.txt"
[[ -s "$FILE" ]] || { echo "$FILE missing or empty"; exit 1; }
grep -q "certificates.mock.cert-manager.io" "$FILE" || { echo "Missing certificates CRD in $FILE"; exit 1; }
grep -q "issuers.mock.cert-manager.io" "$FILE" || { echo "Missing issuers CRD in $FILE"; exit 1; }
echo "CRD list file verified"
exit 0
