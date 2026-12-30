# CKA 2026 Real-Exam Mock #1 (`cka-003`) — Step-by-Step Solutions

> All solutions below use fast, human-friendly CKA workflows: imperative `kubectl` one-liners where possible, and `get -o yaml` → edit → `apply` (or `kubectl edit`) instead of fragile nested JSON patches.

---

## Q1 — MariaDB PV/PVC Recovery (`q01-mariadb`)

Create the matching PVC, point the existing Deployment manifest to it, and apply:

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mariadb
  namespace: q01-mariadb
spec:
  storageClassName: manual-mariadb
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 250Mi
EOF

# Open /tmp/exam/q01-mariadb-deploy.yaml and set claimName: mariadb (or use sed)
sed -i 's/claimName: ""/claimName: mariadb/' /tmp/exam/q01-mariadb-deploy.yaml
kubectl apply -f /tmp/exam/q01-mariadb-deploy.yaml
kubectl rollout status deploy/mariadb -n q01-mariadb
```

**Verify:** `kubectl get pvc mariadb -n q01-mariadb && kubectl get deploy mariadb -n q01-mariadb`

**Exam Tip:** Always match `storageClassName`, `accessModes`, and requested size (`<=` PV capacity) against `kubectl get pv q01-mariadb-pv -o yaml` so the PVC binds immediately.

---

## Q2 — Argo CD Helm Template Without CRDs (`q02-argocd-helm`)

Render the chart manifests locally with CRDs disabled, then apply the output file:

```bash
helm template argocd /tmp/exam/charts/argocd-lite \
  --namespace q02-argocd-helm \
  --set crds.install=false > /tmp/exam/q02-argocd-manifest.yaml

kubectl apply -f /tmp/exam/q02-argocd-manifest.yaml
```

**Verify:** `grep -c "kind: CustomResourceDefinition" /tmp/exam/q02-argocd-manifest.yaml; kubectl get deploy,cm -n q02-argocd-helm`

**Exam Tip:** Check the chart's values key with `helm show values <chart>` so you don't guess the CRD toggle flag name (`crds.install=false`).

---

## Q3 — Sidecar Log Streaming (`q03-sidecar`)

Export the Deployment, edit it to add the shared `emptyDir` volume and `log-sidecar` container, then apply:

```bash
kubectl get deploy webapp -n q03-sidecar -o yaml > /tmp/exam/q03-webapp.yaml
vi /tmp/exam/q03-webapp.yaml
```

Update `spec.template.spec` to look like this:

```yaml
spec:
  template:
    spec:
      volumes:
      - name: varlog
        emptyDir: {}
      containers:
      - name: webapp
        # ...keep existing image/command fields...
        volumeMounts:
        - name: varlog
          mountPath: /var/log
      - name: log-sidecar
        image: busybox:1.36
        command: ["/bin/sh", "-c", "tail -f /var/log/webapp.log"]
        volumeMounts:
        - name: varlog
          mountPath: /var/log
```

Apply and wait for rollout:

```bash
kubectl apply -f /tmp/exam/q03-webapp.yaml
kubectl rollout status deploy/webapp -n q03-sidecar
```

**Verify:** `kubectl logs deploy/webapp -n q03-sidecar -c log-sidecar --tail=5`

**Exam Tip:** Dumping to a YAML file is far less error-prone than JSON patching nested `volumes`/`volumeMounts`, and lets you double-check indentation before applying.

---

## Q4 — Resource Requests & Limits Matching Init + Main (`q04-resources`)

Scale down to `0`, export and edit the Deployment so `init-setup` and `app` share identical requests/limits, apply, and scale back to `3`:

```bash
kubectl scale deploy api-worker -n q04-resources --replicas=0
kubectl get deploy api-worker -n q04-resources -o yaml > /tmp/exam/q04-api-worker.yaml
vi /tmp/exam/q04-api-worker.yaml
```

Set the exact same `resources` block under both `initContainers[0]` (`init-setup`) and `containers[0]` (`app`):

```yaml
      initContainers:
      - name: init-setup
        # ...keep existing fields...
        resources:
          requests:
            cpu: "50m"
            memory: "64Mi"
          limits:
            cpu: "100m"
            memory: "128Mi"
      containers:
      - name: app
        # ...keep existing fields...
        resources:
          requests:
            cpu: "50m"
            memory: "64Mi"
          limits:
            cpu: "100m"
            memory: "128Mi"
```

Apply and scale back up:

```bash
kubectl apply -f /tmp/exam/q04-api-worker.yaml
kubectl scale deploy api-worker -n q04-resources --replicas=3
kubectl rollout status deploy/api-worker -n q04-resources
```

**Verify:** `kubectl get deploy api-worker -n q04-resources -o jsonpath='{.spec.template.spec.initContainers[0].resources}{"\n"}{.spec.template.spec.containers[0].resources}{"\n"}'`

**Exam Tip:** Remember the validation checks exact equality between `initContainers[0].resources` and `containers[0].resources` — copy-paste the block so formatting and values match 100%.

---

## Q5 — HPA `autoscaling/v2` with Stabilization Window (`q05-hpa`)

Generate the HPA with `kubectl autoscale --dry-run=client -o yaml`, add the `behavior.scaleDown` block, and apply:

```bash
kubectl autoscale deploy web-hpa -n q05-hpa \
  --cpu-percent=50 --min=1 --max=4 \
  --dry-run=client -o yaml > /tmp/exam/q05-hpa.yaml
vi /tmp/exam/q05-hpa.yaml
```

Add `behavior` under `spec`:

```yaml
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
```

Apply:

```bash
kubectl apply -f /tmp/exam/q05-hpa.yaml
```

**Verify:** `kubectl get hpa web-hpa -n q05-hpa -o yaml | grep -A3 -E 'metrics:|behavior:'`

**Exam Tip:** `kubectl autoscale` generates `autoscaling/v2` automatically, saving you from typing `scaleTargetRef` and `metrics` boilerplate by hand.

---

## Q6 — CRD Inspection & Custom Resource (`q06-crds`)

Capture the CRD list and `kubectl explain` output, then create the `Certificate` CR:

```bash
kubectl get crd | grep mock.cert-manager.io > /tmp/exam/q06-crds.txt
kubectl explain certificate.spec.subject > /tmp/exam/q06-subject.txt

kubectl apply -f - <<'EOF'
apiVersion: mock.cert-manager.io/v1
kind: Certificate
metadata:
  name: app-cert
  namespace: q06-crds
spec:
  secretName: app-cert-tls
  commonName: app.example.local
EOF
```

**Verify:** `cat /tmp/exam/q06-crds.txt && kubectl get certificate.mock.cert-manager.io app-cert -n q06-crds`

**Exam Tip:** Use the full resource name (`certificate.mock.cert-manager.io`) if multiple API groups ever define a `Certificate` CRD.

---

## Q7 — PriorityClass & Deployment Update (`q07-priority`)

Create the PriorityClass imperatively, then set `priorityClassName` with `kubectl edit`:

```bash
kubectl create priorityclass q07-high-priority --value=999 --global-default=false
kubectl edit deploy busybox-logger -n q07-priority
```

Under `spec.template.spec`, add:

```yaml
      priorityClassName: q07-high-priority
```

Wait for the rollout:

```bash
kubectl rollout status deploy/busybox-logger -n q07-priority
```

**Verify:** `kubectl get deploy busybox-logger -n q07-priority -o jsonpath='{.spec.template.spec.priorityClassName}{"\n"}'`

**Exam Tip:** `PriorityClass` is cluster-scoped (no `-n` flag), and `value` must be set at creation time because it is immutable afterward.

---

## Q8 — Least-Privilege NetworkPolicy (`q08-netpol`)

Inspect the candidate YAML files in `/tmp/exam/q08-netpol/` and apply `policy-c.yaml`, which combines `namespaceSelector` and `podSelector` in a single `from` item (logical **AND**) for `app: backend` on TCP `80`:

```bash
kubectl apply -f /tmp/exam/q08-netpol/policy-c.yaml
```

**Verify:** `kubectl describe netpol allow-frontend-to-backend -n q08-netpol`

**Exam Tip:** Two separate `-` entries under `from:` mean logical **OR** (too permissive); putting both selectors under one `-` means logical **AND** (least privilege).

---

## Q9 — Taints & Tolerations (`q09-taints`)

Read the target worker node name, taint it imperatively, and create the tolerant Pod pinned to that node:

```bash
WORKER=$(cat /tmp/exam/q09-worker-node.txt)
kubectl taint nodes "$WORKER" permission-q09=granted:NoSchedule

kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: tolerant-pod
  namespace: q09-taints
spec:
  nodeName: $WORKER
  containers:
  - name: busybox
    image: busybox:1.36
    command: ["sleep", "3600"]
  tolerations:
  - key: permission-q09
    operator: Equal
    value: granted
    effect: NoSchedule
EOF
```

**Verify:** `kubectl get pod tolerant-pod -n q09-taints -o wide`

**Exam Tip:** Taint syntax is `<key>=<value>:<effect>` (no quotes needed unless values have special chars), and a toleration must match key, value, and effect when using `operator: Equal`.

---

## Q10 — Gateway API Migration (`q10-gateway`)

Create the HTTPS `Gateway` and matching `HTTPRoute`:

```bash
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: web-gateway
  namespace: q10-gateway
spec:
  gatewayClassName: q10-nginx-class
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: gateway.web.k8s.local
    tls:
      mode: Terminate
      certificateRefs:
      - kind: Secret
        name: web-tls
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: web-route
  namespace: q10-gateway
spec:
  parentRefs:
  - name: web-gateway
  hostnames:
  - gateway.web.k8s.local
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: web-service
      port: 80
EOF
```

**Verify:** `kubectl get gateway,httproute -n q10-gateway`

**Exam Tip:** In Gateway API, TLS lives on the `Gateway` listener (`tls.mode: Terminate`), while path routing and `backendRefs` live on the `HTTPRoute`.

---

## Q11 — Ingress Routing (`q11-ingress`)

Create the Ingress imperatively (append `*` to `/echo` so `kubectl` sets `pathType: Prefix` while keeping `path: /echo`):

```bash
kubectl create ingress echo -n q11-ingress \
  --rule="example.org/echo*=echo-service:8080"
```

**Verify:** `kubectl get ingress echo -n q11-ingress -o yaml | grep -A8 rules:`

**Exam Tip:** In `kubectl create ingress --rule`, a trailing `*` sets `pathType: Prefix` and is stripped from the resulting `path` field automatically.

---

## Q12 — Default StorageClass (`q12-sc`)

Create the new default StorageClass and remove the default annotation from `local-path`:

```bash
kubectl apply -f - <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: q12-local-storage
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
EOF

kubectl annotate sc local-path storageclass.kubernetes.io/is-default-class="false" --overwrite
```

**Verify:** `kubectl get sc`

**Exam Tip:** The annotation value must be the quoted string `"true"` / `"false"` (not a YAML boolean), and don't forget `--overwrite` when updating an existing StorageClass.

---

## Q13 — NodePort Service Exposure (`q13-nodeport`)

Edit the Deployment to expose named container port `http: 80/TCP`:

```bash
kubectl edit deploy nodeport-deployment -n q13-nodeport
```

Under `spec.template.spec.containers[0]` (`nginx`), add:

```yaml
        ports:
        - name: http
          containerPort: 80
          protocol: TCP
```

Generate the NodePort Service with `kubectl expose --dry-run=client -o yaml`, add `nodePort: 30080`, and apply:

```bash
kubectl expose deploy nodeport-deployment -n q13-nodeport \
  --name=nodeport-service --type=NodePort --port=80 --target-port=80 \
  --dry-run=client -o yaml > /tmp/exam/q13-svc.yaml
vi /tmp/exam/q13-svc.yaml
```

Add `nodePort: 30080` under `spec.ports[0]`, then apply:

```bash
kubectl apply -f /tmp/exam/q13-svc.yaml
```

**Verify:** `kubectl get svc,endpoints nodeport-service -n q13-nodeport`

**Exam Tip:** `kubectl expose` auto-copies the Deployment's selector labels for you — just add `nodePort: 30080` in the dry-run YAML and apply.

---

## Q14 — TLSv1.3-Only Nginx Config (`q14-tls`)

Edit the ConfigMap to remove `TLSv1.2`, then restart the Deployment so pods reload the mounted file:

```bash
kubectl edit cm nginx-config -n q14-tls
# Change: ssl_protocols TLSv1.2 TLSv1.3;  ->  ssl_protocols TLSv1.3;

kubectl rollout restart deploy/nginx-static -n q14-tls
kubectl rollout status deploy/nginx-static -n q14-tls
```

**Verify:** `kubectl exec deploy/nginx-static -n q14-tls -- grep ssl_protocols /etc/nginx/nginx.conf`

**Exam Tip:** Updating a ConfigMap does **not** automatically reload Nginx inside running pods — always run `kubectl rollout restart` after editing config files.

---

## Q15 — RBAC ServiceAccount + Role + RoleBinding (`q15-rbac`)

Create the ServiceAccount and RoleBinding imperatively, and use YAML for the two-rule Role:

```bash
kubectl create sa dev-sa -n q15-rbac

kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-manager
  namespace: q15-rbac
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list", "watch", "create", "delete"]
- apiGroups: [""]
  resources: ["services"]
  verbs: ["get", "list"]
EOF

kubectl create rolebinding dev-pod-binding -n q15-rbac \
  --role=pod-manager --serviceaccount=q15-rbac:dev-sa
```

**Verify:** `kubectl auth can-i create pods -n q15-rbac --as=system:serviceaccount:q15-rbac:dev-sa && kubectl auth can-i delete services -n q15-rbac --as=system:serviceaccount:q15-rbac:dev-sa`

**Exam Tip:** Always double-check permissions with `kubectl auth can-i ... --as=system:serviceaccount:<ns>:<sa>` for both allowed and denied actions.

---

## Q16 — Broken Deployment & Service Troubleshooting (`q16-troubleshoot`)

Create the missing ConfigMap so `payments-api` starts cleanly, then fix the Service selector in `kubectl edit`:

```bash
kubectl create cm payments-cfg -n q16-troubleshoot --from-literal=APP_ENV=prod
kubectl edit svc payments-svc -n q16-troubleshoot
# Change spec.selector.app to: payments-api

kubectl rollout status deploy/payments-api -n q16-troubleshoot
```

**Verify:** `kubectl get deploy payments-api -n q16-troubleshoot && kubectl get endpoints payments-svc -n q16-troubleshoot`

**Exam Tip:** When a Service has empty `<none>` endpoints, compare `kubectl get svc <svc> -o yaml` selector directly against `kubectl get pods --show-labels`.
