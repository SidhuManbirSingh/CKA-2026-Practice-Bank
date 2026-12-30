#!/bin/bash
set -e
kubectl create namespace q16-multicontainer-debug --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: log-processor
  namespace: q16-multicontainer-debug
spec:
  volumes:
  - name: shared-logs
    emptyDir: {}
  containers:
  - name: writer
    image: busybox:1.36
    command: ["/bin/sh", "-c", "mkdir -p /var/log/app; while true; do echo 'log-entry-ok' >> /var/log/app/events.log; sleep 2; done"]
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/app
  - name: reader
    image: busybox:1.36
    command: ["/bin/sh", "-c", "tail -F /var/log/wrong/events.log"]
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/other
EOF
echo "Setup completed for Q16 (q16-multicontainer-debug)"
