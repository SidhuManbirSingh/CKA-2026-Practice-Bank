#!/bin/bash
set -e

kubectl create namespace d05-gateway --dry-run=client -o yaml | kubectl apply -f -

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
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: d05-gateway
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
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
  name: web-svc
  namespace: d05-gateway
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF

kubectl delete gateway web-gateway -n d05-gateway --ignore-not-found
kubectl delete httproute web-route -n d05-gateway --ignore-not-found
echo "Setup completed for cka-005 Q5 (d05-gateway)"
