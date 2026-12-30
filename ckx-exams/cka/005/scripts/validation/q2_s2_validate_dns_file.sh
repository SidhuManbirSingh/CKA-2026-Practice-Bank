#!/bin/bash
set -e

FILE="/tmp/exam/dns.txt"
if [[ ! -s "$FILE" ]]; then
  echo "$FILE does not exist or is empty"
  exit 1
fi

grep -q "api-svc.d02-dns.svc.cluster.local" "$FILE" || {
  echo "$FILE missing api-svc.d02-dns.svc.cluster.local"
  exit 1
}

grep -q "Address" "$FILE" || {
  echo "$FILE missing nslookup Address record"
  exit 1
}

echo "DNS output file validation passed"
exit 0
