# CKA 2026 Real-Exam Mock #2 (`cka-004`) — Step-by-Step Solutions

---

## Q1 — ConfigMap + Secret `envFrom` & Volume Mount (`q01-config`)
```bash
kubectl create cm app-config -n q01-config --from-literal=APP_MODE=production --from-literal=LOG_LEVEL=debug
kubectl create secret generic db-creds -n q01-config --from-literal=DB_USER=admin --from-literal=DB_PASS='s3cretP@ss'

kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: q01-config
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    envFrom:
    - configMapRef:
        name: app-config
    - secretRef:
        name: db-creds
    volumeMounts:
    - name: cfg
      mountPath: /etc/config
  volumes:
  - name: cfg
    configMap:
      name: app-config
EOF
```

---

## Q2 — InitContainer & Native Sidecar (`q02-init-sidecar`)
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: logger
  namespace: q02-init-sidecar
spec:
  volumes:
  - name: log-vol
    emptyDir: {}
  initContainers:
  - name: log-agent
    image: busybox:1.36
    restartPolicy: Always
    command: ["/bin/sh", "-c", "tail -F /var/log/app/app.log"]
    volumeMounts:
    - name: log-vol
      mountPath: /var/log/app
  containers:
  - name: app
    image: busybox:1.36
    command: ["/bin/sh", "-c", "while true; do echo 'app running' >> /var/log/app/app.log; sleep 2; done"]
    volumeMounts:
    - name: log-vol
      mountPath: /var/log/app
EOF
```

---

## Q3 — Rolling Update & Rollback (`q03-rollout`)
```bash
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: webapp
  namespace: q03-rollout
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      containers:
      - name: nginx
        image: nginx:1.26-alpine
EOF
kubectl rollout status deploy/webapp -n q03-rollout
kubectl set image deploy/webapp nginx=nginx:1.27-alpine -n q03-rollout
kubectl rollout status deploy/webapp -n q03-rollout
kubectl rollout undo deploy/webapp -n q03-rollout
kubectl rollout status deploy/webapp -n q03-rollout
```

---

## Q4 — StatefulSet & Headless Service (`q04-statefulset`)
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: mysql
  namespace: q04-statefulset
spec:
  clusterIP: None
  selector:
    app: mysql
  ports:
  - port: 3306
    targetPort: 3306
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: mysql
  namespace: q04-statefulset
spec:
  serviceName: mysql
  replicas: 2
  selector:
    matchLabels:
      app: mysql
  template:
    metadata:
      labels:
        app: mysql
    spec:
      containers:
      - name: mysql
        image: busybox:1.36
        command: ["sleep", "3600"]
        ports:
        - containerPort: 3306
        volumeMounts:
        - name: data
          mountPath: /data
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: ["ReadWriteOnce"]
      storageClassName: q04-sts-sc
      resources:
        requests:
          storage: 100Mi
EOF
```

---

## Q5 — Job & CronJob (`q05-jobs`)
```bash
kubectl apply -f - <<EOF
apiVersion: batch/v1
kind: Job
metadata:
  name: cleanup-job
  namespace: q05-jobs
spec:
  completions: 2
  parallelism: 1
  backoffLimit: 3
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: cleanup
        image: busybox:1.36
        command: ["echo", "Cleanup complete"]
---
apiVersion: batch/v1
kind: CronJob
metadata:
  name: hourly-backup
  namespace: q05-jobs
spec:
  schedule: "0 * * * *"
  successfulJobsHistoryLimit: 3
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: backup
            image: busybox:1.36
            command: ["echo", "backup"]
EOF
```

---

## Q6 — ResourceQuota + LimitRange + PDB (`q06-quotas`)
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: ResourceQuota
metadata:
  name: team-quota
  namespace: q06-quotas
spec:
  hard:
    requests.cpu: "2"
    requests.memory: 2Gi
---
apiVersion: v1
kind: LimitRange
metadata:
  name: team-limits
  namespace: q06-quotas
spec:
  limits:
  - type: Container
    min:
      cpu: 50m
      memory: 32Mi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: web-pdb
  namespace: q06-quotas
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: web-pdb
EOF
```

---

## Q7 — NodeAffinity & PodAntiAffinity (`q07-affinity`)
```bash
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-aff
  namespace: q07-affinity
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web-aff
  template:
    metadata:
      labels:
        app: web-aff
    spec:
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            preference:
              matchExpressions:
              - key: disktype-q07
                operator: In
                values: ["ssd"]
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              topologyKey: kubernetes.io/hostname
              labelSelector:
                matchExpressions:
                - key: app
                  operator: In
                  values: ["web-aff"]
      containers:
      - name: nginx
        image: nginx:1.27-alpine
EOF
```

---

## Q8 — ClusterRole + ClusterRoleBinding (`q08-cluster-rbac`)
```bash
kubectl create sa audit-sa -n q08-cluster-rbac
kubectl create clusterrole q08-node-viewer --verb=get,list --resource=nodes
kubectl create clusterrolebinding q08-node-viewer-binding   --clusterrole=q08-node-viewer   --serviceaccount=q08-cluster-rbac:audit-sa
```

---

## Q9 — Static PV (`Retain`) + PVC + Pod (`q09-pv-retain`)
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolume
metadata:
  name: q09-retain-pv
spec:
  capacity:
    storage: 500Mi
  accessModes: ["ReadWriteOnce"]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: q09-manual
  hostPath:
    path: /mnt/data/q09-retain
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: q09-retain-pvc
  namespace: q09-pv-retain
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: q09-manual
  resources:
    requests:
      storage: 500Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: retain-pod
  namespace: q09-pv-retain
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: q09-retain-pvc
EOF
```

---

## Q10 — Node Audit (`q10-node-audit`)
```bash
kubectl get nodes -o custom-columns='NAME:.metadata.name,READY:.status.conditions[?(@.type=="Ready")].status' > /tmp/exam/nodes.txt
# Or:
kubectl get nodes --no-headers > /tmp/exam/nodes.txt
```

---

## Q11 — Multi-Path Ingress (`q11-multi-ingress`)
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: app-ingress
  namespace: q11-multi-ingress
spec:
  rules:
  - host: apps.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web-service
            port:
              number: 80
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api-service
            port:
              number: 8080
EOF
```

---

## Q12 — Gateway API Header/Path Routing (`q12-gw-routing`)
```bash
kubectl apply -f - <<EOF
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: api-route
  namespace: q12-gw-routing
spec:
  parentRefs:
  - name: api-gateway
  hostnames:
  - api.local
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /v1
      headers:
      - type: Exact
        name: X-Canary
        value: "true"
    backendRefs:
    - name: api-v2-svc
      port: 80
  - matches:
    - path:
        type: PathPrefix
        value: /v1
    backendRefs:
    - name: api-v1-svc
      port: 80
EOF
```

---

## Q13 — Zero-Trust Default-Deny + CoreDNS Egress (`q13-zero-trust`)
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: q13-zero-trust
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: q13-zero-trust
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend-backend
  namespace: q13-zero-trust
spec:
  podSelector:
    matchLabels:
      role: backend
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: frontend
    ports:
    - protocol: TCP
      port: 80
EOF
```

---

## Q14 — OOMKilled & Probes Debugging (`q14-probes-oom`)
```bash
kubectl patch deploy buggy-web -n q14-probes-oom --type='strategic' -p='{
  "spec":{"template":{"spec":{"containers":[{
    "name":"nginx",
    "resources":{"requests":{"memory":"32Mi"},"limits":{"memory":"64Mi"}},
    "readinessProbe":{"httpGet":{"path":"/","port":80}},
    "livenessProbe":{"httpGet":{"path":"/","port":80}}
  }]}}}
}'
kubectl rollout status deploy/buggy-web -n q14-probes-oom
```

---

## Q15 — Service Selector & TargetPort Debugging (`q15-svc-debug`)
```bash
kubectl patch svc catalog-svc -n q15-svc-debug -p '{
  "spec":{"selector":{"app":"catalog","tier":"web"},"ports":[{"name":"http","port":80,"targetPort":80}]}
}'
kubectl get endpointslices -n q15-svc-debug -l kubernetes.io/service-name=catalog-svc
```

---

## Q16 — Multi-Container Shared `emptyDir` Troubleshooting (`q16-multicontainer-debug`)
```bash
kubectl delete pod log-processor -n q16-multicontainer-debug
kubectl apply -f - <<EOF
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
    command: ["/bin/sh", "-c", "tail -F /var/log/app/events.log"]
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/app
EOF
```
