# CKA 2026 Real-Exam Mock #2 (`cka-004`) — Step-by-Step Solutions

> All solutions below use fast, human-friendly CKA workflows: imperative `kubectl` one-liners where possible, and `get -o yaml` → edit → `apply` (or `kubectl edit` / `replace --force`) instead of nested JSON patches.

---

## Q1 — ConfigMap + Secret `envFrom` & Volume Mount (`q01-config`)

Create the ConfigMap and Secret imperatively, then generate the Pod skeleton and add `envFrom` + volume mount:

```bash
kubectl create cm app-config -n q01-config \
  --from-literal=APP_MODE=production --from-literal=LOG_LEVEL=debug
kubectl create secret generic db-creds -n q01-config \
  --from-literal=DB_USER=admin --from-literal=DB_PASS='s3cretP@ss'

kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl exec app -n q01-config -- sh -c 'env | grep -E "APP_MODE|LOG_LEVEL|DB_"; cat /etc/config/APP_MODE'`

**Exam Tip:** Single-quote `'s3cretP@ss'` when creating Secrets in bash so special characters never get interpreted by the shell.

---

## Q2 — InitContainer & Native Sidecar (`q02-init-sidecar`)

Define the native sidecar (`log-agent`) inside `initContainers` with `restartPolicy: Always`, sharing an `emptyDir` volume with the main container:

```bash
kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl logs logger -n q02-init-sidecar -c log-agent --tail=5`

**Exam Tip:** Use `tail -F` (uppercase) instead of `tail -f` in sidecars so it doesn't fail if the log file hasn't been created yet when the sidecar starts.

---

## Q3 — Rolling Update & Rollback (`q03-rollout`)

Generate the Deployment YAML, add the `rollingUpdate` strategy, apply, roll forward to `1.27-alpine`, and roll back to `1.26-alpine`:

```bash
kubectl create deploy webapp -n q03-rollout \
  --image=nginx:1.26-alpine --replicas=3 \
  --dry-run=client -o yaml > /tmp/exam/q03-webapp.yaml
vi /tmp/exam/q03-webapp.yaml
```

Add `strategy` under `spec`:

```yaml
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
```

Apply, update, and undo:

```bash
kubectl apply -f /tmp/exam/q03-webapp.yaml
kubectl rollout status deploy/webapp -n q03-rollout
kubectl set image deploy/webapp nginx=nginx:1.27-alpine -n q03-rollout
kubectl rollout status deploy/webapp -n q03-rollout
kubectl rollout undo deploy/webapp -n q03-rollout
kubectl rollout status deploy/webapp -n q03-rollout
```

**Verify:** `kubectl get rs -n q03-rollout && kubectl get deploy webapp -n q03-rollout -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'`

**Exam Tip:** Wait for `kubectl rollout status` after each step so Kubernetes cleanly records both ReplicaSets in rollout history before you undo.

---

## Q4 — StatefulSet & Headless Service (`q04-statefulset`)

Create the headless Service (`clusterIP: None`) and matching StatefulSet with `volumeClaimTemplates`:

```bash
kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl get sts,svc,pvc -n q04-statefulset`

**Exam Tip:** Make sure `spec.serviceName` on the StatefulSet matches the exact name of the headless Service (`clusterIP: None`).

---

## Q5 — Job & CronJob (`q05-jobs`)

Generate both manifests with `--dry-run=client -o yaml`, tweak the schedule/completion fields, and apply:

```bash
kubectl create job cleanup-job -n q05-jobs --image=busybox:1.36 \
  --dry-run=client -o yaml -- echo "Cleanup complete" > /tmp/exam/q05-job.yaml
# Edit /tmp/exam/q05-job.yaml to add under spec:
#   completions: 2
#   parallelism: 1
#   backoffLimit: 3
kubectl apply -f /tmp/exam/q05-job.yaml

kubectl create cronjob hourly-backup -n q05-jobs --image=busybox:1.36 \
  --schedule="0 * * * *" --restart=OnFailure \
  --dry-run=client -o yaml -- echo backup > /tmp/exam/q05-cronjob.yaml
# Edit /tmp/exam/q05-cronjob.yaml to add under spec:
#   successfulJobsHistoryLimit: 3
kubectl apply -f /tmp/exam/q05-cronjob.yaml
```

**Verify:** `kubectl get job,cronjob -n q05-jobs`

**Exam Tip:** `kubectl create job` and `kubectl create cronjob` only take seconds to generate valid `batch/v1` YAML — never write them from memory.

---

## Q6 — ResourceQuota + LimitRange + PDB (`q06-quotas`)

Create the ResourceQuota and PodDisruptionBudget imperatively, and apply the LimitRange YAML:

```bash
kubectl create quota team-quota -n q06-quotas \
  --hard=requests.cpu=2,requests.memory=2Gi

kubectl create pdb web-pdb -n q06-quotas \
  --selector=app=web-pdb --min-available=1

kubectl apply -f - <<'EOF'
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
EOF
```

**Verify:** `kubectl get resourcequota,limitrange,pdb -n q06-quotas`

**Exam Tip:** `kubectl create quota` and `kubectl create pdb` are built-in one-liners — only `LimitRange` needs YAML.

---

## Q7 — NodeAffinity & PodAntiAffinity (`q07-affinity`)

Generate the Deployment YAML, add the `affinity` block under `spec.template.spec`, and apply:

```bash
kubectl create deploy web-aff -n q07-affinity \
  --image=nginx:1.27-alpine --replicas=2 \
  --dry-run=client -o yaml > /tmp/exam/q07-web-aff.yaml
vi /tmp/exam/q07-web-aff.yaml
```

Add `affinity` under `spec.template.spec`:

```yaml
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
```

Apply:

```bash
kubectl apply -f /tmp/exam/q07-web-aff.yaml
kubectl rollout status deploy/web-aff -n q07-affinity
```

**Verify:** `kubectl get deploy web-aff -n q07-affinity && kubectl get pods -n q07-affinity -o wide`

**Exam Tip:** `preferredDuringScheduling...` avoids leaving pods `Pending` if a single-node cluster lacks a matching label or extra worker node.

---

## Q8 — ClusterRole + ClusterRoleBinding (`q08-cluster-rbac`)

Create all three resources purely imperatively:

```bash
kubectl create sa audit-sa -n q08-cluster-rbac
kubectl create clusterrole q08-node-viewer --verb=get,list --resource=nodes
kubectl create clusterrolebinding q08-node-viewer-binding \
  --clusterrole=q08-node-viewer \
  --serviceaccount=q08-cluster-rbac:audit-sa
```

**Verify:** `kubectl auth can-i list nodes --as=system:serviceaccount:q08-cluster-rbac:audit-sa && kubectl auth can-i delete nodes --as=system:serviceaccount:q08-cluster-rbac:audit-sa`

**Exam Tip:** Always use `--serviceaccount=<namespace>:<name>` on `ClusterRoleBinding` so you don't accidentally omit the ServiceAccount's namespace.

---

## Q9 — Static PV (`Retain`) + PVC + Pod (`q09-pv-retain`)

Apply the matching PV, PVC, and Pod:

```bash
kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl get pv q09-retain-pv && kubectl get pvc,pod -n q09-pv-retain`

**Exam Tip:** For static binding, `storageClassName`, `accessModes`, and storage capacity must match between PV and PVC (and `persistentVolumeReclaimPolicy` must be `Retain`).

---

## Q10 — Node Audit (`q10-node-audit`)

Save the node names and `Ready` status directly to `/tmp/exam/nodes.txt`:

```bash
mkdir -p /tmp/exam
kubectl get nodes --no-headers > /tmp/exam/nodes.txt
```

**Verify:** `cat /tmp/exam/nodes.txt`

**Exam Tip:** `kubectl get nodes --no-headers` already includes every node name and its `Ready` status without risking a jsonpath typo.

---

## Q11 — Multi-Path Ingress (`q11-multi-ingress`)

Create the Ingress with both `/` and `/api` Prefix rules:

```bash
kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl describe ingress app-ingress -n q11-multi-ingress`

**Exam Tip:** Double-check each backend's service port (`web-service:80`, `api-service:8080`) with `kubectl get svc -n q11-multi-ingress`.

---

## Q12 — Gateway API Header/Path Routing (`q12-gw-routing`)

Create the `HTTPRoute` with the canary header rule ordered before the default `/v1` rule:

```bash
kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl get httproute api-route -n q12-gw-routing -o yaml`

**Exam Tip:** Quote header values like `"true"` so YAML parses them as strings instead of booleans.

---

## Q13 — Zero-Trust Default-Deny + CoreDNS Egress (`q13-zero-trust`)

Apply the default-deny policy, the CoreDNS egress policy, and the frontend-to-backend ingress policy:

```bash
kubectl apply -f - <<'EOF'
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

**Verify:** `kubectl get netpol -n q13-zero-trust`

**Exam Tip:** Whenever you apply a default-deny `Egress` policy, always add UDP+TCP port `53` to `kube-system` / `k8s-app: kube-dns` or service discovery breaks.

---

## Q14 — OOMKilled & Probes Debugging (`q14-probes-oom`)

Export and edit the Deployment to raise the memory limit from `6Mi` and fix both probe ports to `80`:

```bash
kubectl get deploy buggy-web -n q14-probes-oom -o yaml > /tmp/exam/q14-buggy-web.yaml
vi /tmp/exam/q14-buggy-web.yaml
```

Update the `nginx` container's `resources`, `readinessProbe`, and `livenessProbe`:

```yaml
        resources:
          requests:
            memory: 32Mi
          limits:
            memory: 64Mi
        readinessProbe:
          httpGet:
            path: /
            port: 80
        livenessProbe:
          httpGet:
            path: /
            port: 80
```

Apply and wait for rollout:

```bash
kubectl apply -f /tmp/exam/q14-buggy-web.yaml
kubectl rollout status deploy/buggy-web -n q14-probes-oom
```

**Verify:** `kubectl get deploy buggy-web -n q14-probes-oom && kubectl get pods -n q14-probes-oom`

**Exam Tip:** Always check `kubectl describe pod` for both `OOMKilled` (exit code `137`) and failed probe events — broken deployments often hide two bugs at once.

---

## Q15 — Service Selector & TargetPort Debugging (`q15-svc-debug`)

Fix the Service selector and `targetPort` directly with `kubectl edit`:

```bash
kubectl edit svc catalog-svc -n q15-svc-debug
```

Update `spec` so it matches the pods and container port:

```yaml
spec:
  selector:
    app: catalog
    tier: web
  ports:
  - name: http
    port: 80
    targetPort: 80
```

**Verify:** `kubectl get endpointslices -n q15-svc-debug -l kubernetes.io/service-name=catalog-svc`

**Exam Tip:** Always compare `kubectl get pods -n <ns> --show-labels` against `spec.selector` when EndpointSlices are empty.

---

## Q16 — Multi-Container Shared `emptyDir` Troubleshooting (`q16-multicontainer-debug`)

Dump the broken Pod, edit the shared mount path and reader command, then force-replace it (since Pod volumes/commands are immutable):

```bash
kubectl get pod log-processor -n q16-multicontainer-debug -o yaml > /tmp/exam/q16-log-processor.yaml
vi /tmp/exam/q16-log-processor.yaml
```

Ensure both `writer` and `reader` mount `shared-logs` at `/var/log/app`, and `reader` tails `/var/log/app/events.log`:

```yaml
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
```

Replace the Pod:

```bash
kubectl replace --force -f /tmp/exam/q16-log-processor.yaml
```

**Verify:** `kubectl logs log-processor -n q16-multicontainer-debug -c reader --tail=5`

**Exam Tip:** `kubectl replace --force -f <file>` is the fastest way to recreate a standalone Pod after editing immutable fields like `volumes`, `volumeMounts`, or `command`.
