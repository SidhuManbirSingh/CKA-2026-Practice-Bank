# CKA Drill Pack 005 — Networking, Gateway API & Zero-Trust (Solutions)

> All solutions below use fast, human-friendly CKA workflows: imperative `kubectl` one-liners where possible, and `get -o yaml` → edit → `apply` (or `kubectl edit`) instead of nested JSON patches.

---

## Question 1 — ClusterIP + NodePort Exposure (`d01-nodeport`)

Edit the Deployment to declare named port `http: 80/TCP`:

```bash
kubectl edit deploy catalog -n d01-nodeport
```

Add `ports` under the `nginx` container:

```yaml
        ports:
        - name: http
          containerPort: 80
          protocol: TCP
```

Create the internal `ClusterIP` Service imperatively, and generate the `NodePort` Service YAML so you can add `nodePort: 30080`:

```bash
kubectl expose deploy catalog -n d01-nodeport \
  --name=catalog-internal --type=ClusterIP --port=80 --target-port=http

kubectl expose deploy catalog -n d01-nodeport \
  --name=catalog-nodeport --type=NodePort --port=80 --target-port=http \
  --dry-run=client -o yaml > /tmp/exam/d01-nodeport-svc.yaml
vi /tmp/exam/d01-nodeport-svc.yaml
# Add `nodePort: 30080` under spec.ports[0], then:
kubectl apply -f /tmp/exam/d01-nodeport-svc.yaml
```

**Verify:** `kubectl get svc -n d01-nodeport && kubectl get deploy catalog -n d01-nodeport -o jsonpath='{.spec.template.spec.containers[0].ports}{"\n"}'`

**Exam Tip:** Using `--target-port=http` only works after you name the Deployment's container port `http` — otherwise Services won't resolve the named port.

---

## Question 2 — CoreDNS Resolution (`d02-dns`)

Run a temporary `busybox` Pod to query the Service FQDN and save the output:

```bash
mkdir -p /tmp/exam
kubectl run dns-lookup --rm -i --restart=Never --image=busybox:1.36 -n d02-dns -- \
  nslookup api-svc.d02-dns.svc.cluster.local > /tmp/exam/dns.txt
```

**Verify:** `cat /tmp/exam/dns.txt`

**Exam Tip:** Always use `--rm -i --restart=Never` with `kubectl run` for DNS/curl checks so the helper Pod auto-deletes when the command finishes.

---

## Question 3 — Ingress Single-Host Path Routing (`d03-ingress`)

Create the Ingress imperatively (the trailing `*` sets `pathType: Prefix` while keeping `path: /echo`):

```bash
kubectl create ingress echo-ingress -n d03-ingress \
  --class=nginx \
  --rule="echo.example.org/echo*=echo-svc:8080"
```

**Verify:** `kubectl describe ingress echo-ingress -n d03-ingress`

**Exam Tip:** In `kubectl create ingress --rule`, adding `*` after the path is the fastest shortcut to get `pathType: Prefix` without writing YAML.

---

## Question 4 — Ingress Multi-Path + TLS Secret (`d04-ingress-tls`)

Create the TLS Secret imperatively, then apply the multi-path Ingress with TLS enabled:

```bash
kubectl create secret tls portal-tls -n d04-ingress-tls \
  --cert=/tmp/exam/tls.crt --key=/tmp/exam/tls.key

kubectl apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: portal-ingress
  namespace: d04-ingress-tls
spec:
  ingressClassName: nginx
  tls:
  - hosts:
    - portal.example.org
    secretName: portal-tls
  rules:
  - host: portal.example.org
    http:
      paths:
      - path: /web
        pathType: Prefix
        backend:
          service:
            name: web-svc
            port:
              number: 80
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api-svc
            port:
              number: 8080
EOF
```

**Verify:** `kubectl get secret portal-tls -n d04-ingress-tls && kubectl describe ingress portal-ingress -n d04-ingress-tls`

**Exam Tip:** The hostname in `spec.tls[0].hosts` must match `spec.rules[0].host`, or the Ingress controller will serve a default self-signed certificate.

---

## Question 5 — Gateway API `Gateway` + `HTTPRoute` (`d05-gateway`)

Create the HTTP `Gateway` and attach `web-route` to it:

```bash
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: web-gateway
  namespace: d05-gateway
spec:
  gatewayClassName: nginx-class
  listeners:
  - name: http
    protocol: HTTP
    port: 80
    hostname: app.example.org
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: web-route
  namespace: d05-gateway
spec:
  parentRefs:
  - name: web-gateway
  hostnames:
  - app.example.org
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: web-svc
      port: 80
EOF
```

**Verify:** `kubectl get gateway,httproute -n d05-gateway`

**Exam Tip:** Always double-check that `HTTPRoute.spec.parentRefs[0].name` matches the `Gateway` name and `hostnames` match the listener hostname.

---

## Question 6 — Gateway API `HTTPRoute` Path Prefix & Rewrite (`d06-gw-paths`)

Create `api-route` with `URLRewrite` (`ReplacePrefixMatch: /`) on both `/v1` and `/v2` rules:

```bash
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: api-route
  namespace: d06-gw-paths
spec:
  parentRefs:
  - name: api-gateway
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /v1
    filters:
    - type: URLRewrite
      urlRewrite:
        path:
          type: ReplacePrefixMatch
          replacePrefixMatch: /
    backendRefs:
    - name: v1-svc
      port: 80
  - matches:
    - path:
        type: PathPrefix
        value: /v2
    filters:
    - type: URLRewrite
      urlRewrite:
        path:
          type: ReplacePrefixMatch
          replacePrefixMatch: /
    backendRefs:
    - name: v2-svc
      port: 80
EOF
```

**Verify:** `kubectl get httproute api-route -n d06-gw-paths -o yaml | grep -A4 -E 'value:|filters:'`

**Exam Tip:** If you forget `type: ReplacePrefixMatch` inside `urlRewrite.path`, the API server rejects the `HTTPRoute` on apply.

---

## Question 7 — Zero-Trust Default-Deny Ingress + Egress (`d07-deny`)

Select all Pods with `podSelector: {}` and list both `Ingress` and `Egress` with no allow rules:

```bash
kubectl apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: d07-deny
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
EOF
```

**Verify:** `kubectl describe netpol default-deny-all -n d07-deny`

**Exam Tip:** Leaving `ingress` and `egress` omitted while declaring both in `policyTypes` denies all traffic in both directions.

---

## Question 8 — NetworkPolicy AND vs OR Selector (`d08-netpol-and`)

Put `namespaceSelector` and `podSelector` under the **same** list item (logical **AND**) so `d08-untrusted` is excluded:

```bash
kubectl apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-trusted-frontend
  namespace: d08-netpol-and
spec:
  podSelector:
    matchLabels:
      app: api
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          role: trusted
      podSelector:
        matchLabels:
          tier: frontend
    ports:
    - protocol: TCP
      port: 8080
EOF
```

**Verify:** `kubectl describe netpol allow-trusted-frontend -n d08-netpol-and`

**Exam Tip:** One extra `-` before `podSelector:` flips AND into OR and allows traffic from any `tier: frontend` Pod in untrusted namespaces.

---

## Question 9 — NetworkPolicy Egress for CoreDNS (`d09-netpol-dns`)

Allow `app: worker` Pods to reach CoreDNS (`kube-system` + `k8s-app: kube-dns`) over both UDP and TCP port `53`:

```bash
kubectl apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: d09-netpol-dns
spec:
  podSelector:
    matchLabels:
      app: worker
  policyTypes:
  - Egress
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
EOF
```

**Verify:** `kubectl describe netpol allow-dns-egress -n d09-netpol-dns`

**Exam Tip:** Always include **both** UDP and TCP port `53` in DNS egress policies — large DNS responses fall back to TCP.

---

## Question 10 — Broken Service Selector & TargetPort Fix (`d10-svc-fix`)

Open the Service with `kubectl edit` and fix both the selector and `targetPort`:

```bash
kubectl edit svc payments-svc -n d10-svc-fix
```

Update `spec` to:

```yaml
spec:
  selector:
    app: payments
  ports:
  - name: http
    port: 80
    targetPort: 80
    protocol: TCP
```

**Verify:** `kubectl get endpoints payments-svc -n d10-svc-fix`

**Exam Tip:** Check `kubectl get pods -n d10-svc-fix --show-labels` first — a single typo in `selector` or `targetPort` leaves a Service with zero endpoints.
