# CKA Drill Pack 006 — Storage, Workloads & Troubleshooting (Solutions)

> All solutions below use fast, human-friendly CKA workflows: imperative `kubectl` one-liners where possible, and `get -o yaml` → edit → `apply` (or `kubectl edit`) instead of nested JSON patches.

---

## Question 1 — Dynamic PVC + Pod Mount (`d01-pvc`)

Create the PVC using `local-path` and mount it into `app-pod` at `/usr/share/nginx/html`:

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

**Verify:** `kubectl get pvc app-data -n d01-pvc && kubectl get pod app-pod -n d01-pvc`

**Exam Tip:** With `WaitForFirstConsumer` StorageClasses like `local-path`, the PVC stays `Pending` until a Pod mounts it — apply both together.

---

## Question 2 — Static PV (`Retain`) + Matching PVC + Pod (`d02-pv-retain`)

Apply the static `Retain` PV, matching PVC, and Pod:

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

**Verify:** `kubectl get pv manual-pv && kubectl get pvc,pod -n d02-pv-retain`

**Exam Tip:** PVs are cluster-scoped (no `namespace`), while PVCs are namespaced — don't accidentally put `namespace` under the PV's `metadata`.

---

## Question 3 — Custom StorageClass (`WaitForFirstConsumer`) (`d03-sc`)

Create the non-default StorageClass and a PVC referencing it:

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

**Verify:** `kubectl get sc delayed-local && kubectl get pvc delayed-pvc -n d03-sc`

**Exam Tip:** `delayed-pvc` staying `Pending` is expected here because `volumeBindingMode: WaitForFirstConsumer` waits until a Pod schedules with it.

---

## Question 4 — StatefulSet + Headless Service (`d04-sts`)

Create the headless Service (`clusterIP: None`) and matching StatefulSet with `volumeClaimTemplates`:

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

**Verify:** `kubectl get sts,svc,pvc -n d04-sts`

**Exam Tip:** Check that `volumeClaimTemplates[0].metadata.name` (`data`) matches the `volumeMounts[0].name` (`data`) so pods create `data-cache-0` and `data-cache-1`.

---

## Question 5 — Sidecar + InitContainer Shared `emptyDir` (`d05-sidecar`)

Define both `init-setup` (runs once) and `log-reader` (`restartPolicy: Always`, native sidecar) under `initContainers`, sharing `shared-logs`:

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

**Verify:** `kubectl logs log-pod -n d05-sidecar -c log-reader --tail=5`

**Exam Tip:** `initContainers` execute in order — placing `init-setup` before `log-reader` guarantees `/var/log/app/app.log` already contains `initialized` when the sidecar starts.

---

## Question 6 — Deployment CPU/Memory Requests & Limits (`d06-resources`)

Export the Deployment, set matching `resources` on both `init-prep` and `web`, and apply:

```bash
kubectl get deploy web-app -n d06-resources -o yaml > /tmp/exam/d06-web-app.yaml
vi /tmp/exam/d06-web-app.yaml
```

Update `resources` identically under both `initContainers[0]` (`init-prep`) and `containers[0]` (`web`):

```yaml
      initContainers:
      - name: init-prep
        # ...keep existing fields...
        resources:
          requests:
            cpu: "50m"
            memory: "64Mi"
          limits:
            cpu: "100m"
            memory: "128Mi"
      containers:
      - name: web
        # ...keep existing fields...
        resources:
          requests:
            cpu: "50m"
            memory: "64Mi"
          limits:
            cpu: "100m"
            memory: "128Mi"
```

Apply and wait for rollout:

```bash
kubectl apply -f /tmp/exam/d06-web-app.yaml
kubectl rollout status deploy/web-app -n d06-resources
```

**Verify:** `kubectl get deploy web-app -n d06-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources}{"\n"}{.spec.template.spec.containers[0].resources}{"\n"}'`

**Exam Tip:** `kubectl set resources` doesn't cover init containers directly, so exporting to YAML is the cleanest single-pass way to keep both identical.

---

## Question 7 — HPA (`autoscaling/v2`) with Stabilization Window (`d07-hpa`)

Generate the HPA with `kubectl autoscale --dry-run=client -o yaml`, add `behavior.scaleDown`, and apply:

```bash
kubectl autoscale deploy api-server -n d07-hpa \
  --name=api-hpa --cpu-percent=50 --min=1 --max=5 \
  --dry-run=client -o yaml > /tmp/exam/d07-hpa.yaml
vi /tmp/exam/d07-hpa.yaml
```

Add `behavior` under `spec`:

```yaml
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
```

Apply:

```bash
kubectl apply -f /tmp/exam/d07-hpa.yaml
```

**Verify:** `kubectl get hpa api-hpa -n d07-hpa -o yaml | grep -A3 -E 'metrics:|behavior:'`

**Exam Tip:** Don't forget `--name=api-hpa` — without it, `kubectl autoscale` names the HPA after the Deployment (`api-server`).

---

## Question 8 — PriorityClass + Deployment Update (`d08-priority`)

Create the PriorityClass imperatively, then set `priorityClassName` with `kubectl edit`:

```bash
kubectl create priorityclass high-priority-drill --value=999 --description="High priority drill"
kubectl edit deploy batch-worker -n d08-priority
```

Under `spec.template.spec`, add:

```yaml
      priorityClassName: high-priority-drill
```

**Verify:** `kubectl get priorityclass high-priority-drill && kubectl get deploy batch-worker -n d08-priority -o jsonpath='{.spec.template.spec.priorityClassName}{"\n"}'`

**Exam Tip:** Verify `globalDefault` is not set to `true` — `kubectl create priorityclass` leaves it `false` by default.

---

## Question 9 — Taints/Tolerations + NodeSelector (`d09-taints`)

Label and taint the target node imperatively, then apply the Pod with matching `nodeSelector` and `tolerations`:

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

**Verify:** `kubectl get pod dedicated-pod -n d09-taints -o wide`

**Exam Tip:** Always quote `"true"` in YAML toleration values so it stays a string instead of a boolean (`true`), which would fail API validation.

---

## Question 10 — Troubleshooting `CrashLoopBackOff` / `CreateContainerConfigError` / `OOMKilled` (`d10-debug`)

Fix each Deployment cleanly using imperative commands plus one quick YAML edit:

```bash
# 1. Fix crash-app: create missing ConfigMap and mount it at /etc/app
kubectl create configmap app-config -n d10-debug --from-literal=app.conf=ready
kubectl edit deploy crash-app -n d10-debug
```

Inside `crash-app`, add the volume and mount:

```yaml
      volumes:
      - name: app-config-vol
        configMap:
          name: app-config
      containers:
      - name: app
        # ...keep existing fields...
        volumeMounts:
        - name: app-config-vol
          mountPath: /etc/app
```

Then fix the remaining two Deployments with fast one-liners:

```bash
# 2. Fix config-err-app: create missing Secret
kubectl create secret generic api-secret -n d10-debug --from-literal=API_KEY=drill-secret

# 3. Fix oom-app: raise memory limit imperatively
kubectl set resources deploy oom-app -n d10-debug \
  --requests=memory=32Mi --limits=memory=64Mi
```

**Verify:** `kubectl get deploy,pods -n d10-debug`

**Exam Tip:** `kubectl set resources` is a huge time-saver on the real exam whenever you only need to bump CPU/memory on an existing Deployment's main container.
