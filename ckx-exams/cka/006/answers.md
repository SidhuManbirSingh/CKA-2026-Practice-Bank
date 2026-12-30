# CKA Drill Pack 006 — Storage, Workloads & Troubleshooting (Solutions)

## Question 1 — Dynamic PVC + Pod Mount (`d01-pvc`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: app-data
  namespace: d01-pvc
spec:
  storageClassName: local-path
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: app-pod
  namespace: d01-pvc
spec:
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    volumeMounts:
    - name: web-data
      mountPath: /usr/share/nginx/html
  volumes:
  - name: web-data
    persistentVolumeClaim:
      claimName: app-data
EOF
```

---

## Question 2 — Static PV (`Retain`) + Matching PVC + Pod (`d02-pv-retain`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: manual-pv
spec:
  capacity:
    storage: 500Mi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath:
    path: /mnt/d02-data
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: manual-pvc
  namespace: d02-pv-retain
spec:
  storageClassName: manual
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 500Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: manual-pod
  namespace: d02-pv-retain
spec:
  containers:
  - name: busybox
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: manual-pvc
EOF
```

---

## Question 3 — Custom StorageClass (`WaitForFirstConsumer`) (`d03-sc`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: delayed-local
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: delayed-pvc
  namespace: d03-sc
spec:
  storageClassName: delayed-local
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 256Mi
EOF
```

---

## Question 4 — StatefulSet + Headless Service (`d04-sts`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: cache-svc
  namespace: d04-sts
spec:
  clusterIP: None
  selector:
    app: cache
  ports:
  - name: redis
    port: 6379
    targetPort: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: cache
  namespace: d04-sts
spec:
  serviceName: cache-svc
  replicas: 2
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
      - name: cache
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: data
          mountPath: /data
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      storageClassName: local-path
      accessModes:
      - ReadWriteOnce
      resources:
        requests:
          storage: 256Mi
EOF
```

---

## Question 5 — Sidecar + InitContainer Shared `emptyDir` (`d05-sidecar`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: log-pod
  namespace: d05-sidecar
spec:
  initContainers:
  - name: init-setup
    image: busybox:1.36
    command: ["sh", "-c", "touch /var/log/app/app.log && echo initialized >> /var/log/app/app.log"]
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/app
  - name: log-reader
    image: busybox:1.36
    restartPolicy: Always
    command: ["sh", "-c", "tail -F /var/log/app/app.log"]
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/app
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh", "-c", "while true; do echo running >> /var/log/app/app.log; sleep 5; done"]
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/app
  volumes:
  - name: shared-logs
    emptyDir: {}
EOF
```

---

## Question 6 — Deployment CPU/Memory Requests & Limits (`d06-resources`)

```bash
kubectl patch deployment web-app -n d06-resources --type=strategic -p '{
  "spec": {
    "template": {
      "spec": {
        "initContainers": [{
          "name": "init-prep",
          "resources": {
            "requests": {"cpu": "50m", "memory": "64Mi"},
            "limits": {"cpu": "100m", "memory": "128Mi"}
          }
        }],
        "containers": [{
          "name": "web",
          "resources": {
            "requests": {"cpu": "50m", "memory": "64Mi"},
            "limits": {"cpu": "100m", "memory": "128Mi"}
          }
        }]
      }
    }
  }
}'
kubectl rollout status deployment web-app -n d06-resources
```

---

## Question 7 — HPA (`autoscaling/v2`) with Stabilization Window (`d07-hpa`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: api-hpa
  namespace: d07-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api-server
  minReplicas: 1
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
EOF
```

---

## Question 8 — PriorityClass + Patching Deployment (`d08-priority`)

```bash
kubectl create priorityclass high-priority-drill --value=999 --description="High priority drill"

kubectl patch deployment batch-worker -n d08-priority -p '{
  "spec": {
    "template": {
      "spec": {
        "priorityClassName": "high-priority-drill"
      }
    }
  }
}'
```

---

## Question 9 — Taints/Tolerations + NodeSelector (`d09-taints`)

```bash
NODE=$(cat /tmp/exam/d09_target_node.txt)
kubectl label node "$NODE" workload=dedicated --overwrite
kubectl taint node "$NODE" dedicated=true:NoSchedule --overwrite

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: dedicated-pod
  namespace: d09-taints
spec:
  nodeSelector:
    workload: dedicated
  tolerations:
  - key: dedicated
    operator: Equal
    value: "true"
    effect: NoSchedule
  containers:
  - name: nginx
    image: nginx:1.27-alpine
EOF
```

---

## Question 10 — Troubleshooting `CrashLoopBackOff` / `CreateContainerConfigError` / `OOMKilled` (`d10-debug`)

```bash
# 1. Fix crash-app
kubectl create configmap app-config -n d10-debug --from-literal=app.conf=ready
kubectl patch deployment crash-app -n d10-debug --type=strategic -p '{
  "spec": {
    "template": {
      "spec": {
        "volumes": [{"name": "app-config-vol", "configMap": {"name": "app-config"}}],
        "containers": [{
          "name": "app",
          "volumeMounts": [{"name": "app-config-vol", "mountPath": "/etc/app"}]
        }]
      }
    }
  }
}'

# 2. Fix config-err-app
kubectl create secret generic api-secret -n d10-debug --from-literal=API_KEY=drill-secret

# 3. Fix oom-app
kubectl patch deployment oom-app -n d10-debug --type=strategic -p '{
  "spec": {
    "template": {
      "spec": {
        "containers": [{
          "name": "app",
          "resources": {
            "requests": {"memory": "32Mi"},
            "limits": {"memory": "64Mi"}
          }
        }]
      }
    }
  }
}'

kubectl get deploy -n d10-debug
```
