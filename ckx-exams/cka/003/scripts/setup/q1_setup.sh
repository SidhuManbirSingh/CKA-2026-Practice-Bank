#!/bin/bash
set -e

kubectl create namespace q01-mariadb --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: PersistentVolume
metadata:
  name: q01-mariadb-pv
  labels:
    app: mariadb
spec:
  capacity:
    storage: 250Mi
  volumeMode: Filesystem
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual-mariadb
  hostPath:
    path: /mnt/data/q01-mariadb
EOF

# Remove stale claimRef if re-running setup
kubectl patch pv q01-mariadb-pv --type=json -p='[{"op":"remove","path":"/spec/claimRef"}]' 2>/dev/null || true

mkdir -p /tmp/exam
cat <<EOF > /tmp/exam/q01-mariadb-deploy.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mariadb
  namespace: q01-mariadb
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mariadb
  template:
    metadata:
      labels:
        app: mariadb
    spec:
      containers:
      - name: mariadb
        image: busybox:1.36
        command: ["/bin/sh", "-c", "echo mariadb-ready > /var/lib/mysql/status && sleep 3600"]
        volumeMounts:
        - name: mariadb-storage
          mountPath: /var/lib/mysql
      volumes:
      - name: mariadb-storage
        persistentVolumeClaim:
          claimName: ""
EOF

echo "Setup completed for Q1 (q01-mariadb)"
