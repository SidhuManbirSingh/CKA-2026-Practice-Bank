#!/bin/bash
set -e

kubectl create namespace d06-gw-paths --dry-run=client -o yaml | kubectl apply -f -

if ! kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1; then
  kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.0/standard-install.yaml
  kubectl wait --for=condition=established --timeout=60s crd/gateways.gateway.networking.k8s.io
  kubectl wait --for=condition=established --timeout=60s crd/httproutes.gateway.networking.k8s.io
  kubectl wait --for=condition=established --timeout=60s crd/gatewayclasses.gateway.networking.k8s.io
fi

kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: nginx-class
spec:
  controllerName: example.net/nginx-gateway-controller
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: api-gateway
  namespace: d06-gw-paths
spec:
  gatewayClassName: nginx-class
  listeners:
  - name: http
    protocol: HTTP
    port: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: v1-app
  namespace: d06-gw-paths
spec:
  replicas: 1
  selector:
    matchLabels:
      app: v1
  template:
    metadata:
      labels:
        app: v1
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: v1-svc
  namespace: d06-gw-paths
spec:
  selector:
    app: v1
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: v2-app
  namespace: d06-gw-paths
spec:
  replicas: 1
  selector:
    matchLabels:
      app: v2
  template:
    metadata:
      labels:
        app: v2
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: v2-svc
  namespace: d06-gw-paths
spec:
  selector:
    app: v2
  ports:
  - port: 80
    targetPort: 80
EOF

kubectl delete httproute api-route -n d06-gw-paths --ignore-not-found
echo "Setup completed for cka-005 Q6 (d06-gw-paths)"
