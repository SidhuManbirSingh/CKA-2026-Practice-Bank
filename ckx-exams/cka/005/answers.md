# CKA Drill Pack 005 — Networking, Gateway API & Zero-Trust (Solutions)

## Question 1 — ClusterIP + NodePort Exposure (`d01-nodeport`)

```bash
kubectl patch deployment catalog -n d01-nodeport --type=strategic -p '{
  "spec": {
    "template": {
      "spec": {
        "containers": [{
          "name": "nginx",
          "ports": [{"name": "http", "containerPort": 80, "protocol": "TCP"}]
        }]
      }
    }
  }
}'

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: catalog-internal
  namespace: d01-nodeport
spec:
  type: ClusterIP
  selector:
    app: catalog
  ports:
  - port: 80
    targetPort: http
    protocol: TCP
---
apiVersion: v1
kind: Service
metadata:
  name: catalog-nodeport
  namespace: d01-nodeport
spec:
  type: NodePort
  selector:
    app: catalog
  ports:
  - port: 80
    targetPort: http
    protocol: TCP
    nodePort: 30080
EOF
```

---

## Question 2 — CoreDNS Resolution (`d02-dns`)

```bash
mkdir -p /tmp/exam
kubectl run dns-lookup --rm -i --restart=Never --image=busybox:1.36 -n d02-dns -- \
  nslookup api-svc.d02-dns.svc.cluster.local > /tmp/exam/dns.txt
cat /tmp/exam/dns.txt
```

---

## Question 3 — Ingress Single-Host Path Routing (`d03-ingress`)

```bash
kubectl apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: echo-ingress
  namespace: d03-ingress
spec:
  ingressClassName: nginx
  rules:
  - host: echo.example.org
    http:
      paths:
      - path: /echo
        pathType: Prefix
        backend:
          service:
            name: echo-svc
            port:
              number: 8080
EOF
```

---

## Question 4 — Ingress Multi-Path + TLS Secret (`d04-ingress-tls`)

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

---

## Question 5 — Gateway API `Gateway` + `HTTPRoute` (`d05-gateway`)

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

---

## Question 6 — Gateway API `HTTPRoute` Path Prefix & Rewrite (`d06-gw-paths`)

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

---

## Question 7 — Zero-Trust Default-Deny Ingress + Egress (`d07-deny`)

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

---

## Question 8 — NetworkPolicy AND vs OR Selector (`d08-netpol-and`)

> Notice that `namespaceSelector` and `podSelector` are under the **same** list item (`- namespaceSelector: ...`) to express logical **AND**. Putting `- podSelector:` on its own dash would be logical **OR** and allow `d08-untrusted`.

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

---

## Question 9 — NetworkPolicy Egress for CoreDNS (`d09-netpol-dns`)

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

---

## Question 10 — Broken Service Selector & TargetPort Fix (`d10-svc-fix`)

```bash
kubectl patch svc payments-svc -n d10-svc-fix --type=merge -p '{
  "spec": {
    "selector": {"app": "payments"},
    "ports": [{"name": "http", "port": 80, "targetPort": 80, "protocol": "TCP"}]
  }
}'
kubectl get endpoints payments-svc -n d10-svc-fix
```
