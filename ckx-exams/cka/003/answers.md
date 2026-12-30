# CKA 2026 Real-Exam Mock #1 (`cka-003`) — Step-by-Step Solutions

---

## Q1 — MariaDB PV/PVC Recovery (`q01-mariadb`)
```bash
kubectl apply -f - <<EOF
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

sed -i 's/claimName: ""/claimName: mariadb/' /tmp/exam/q01-mariadb-deploy.yaml
kubectl apply -f /tmp/exam/q01-mariadb-deploy.yaml
kubectl rollout status deploy/mariadb -n q01-mariadb
```

---

## Q2 — Argo CD Helm Template Without CRDs (`q02-argocd-helm`)
```bash
helm template argocd /tmp/exam/charts/argocd-lite   --namespace q02-argocd-helm   --set crds.install=false > /tmp/exam/q02-argocd-manifest.yaml

kubectl apply -f /tmp/exam/q02-argocd-manifest.yaml
```

---

## Q3 — Sidecar Log Streaming (`q03-sidecar`)
```bash
kubectl patch deploy webapp -n q03-sidecar --type='json' -p='[
  {"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"varlog","emptyDir":{}}]},
  {"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"varlog","mountPath":"/var/log"}]},
  {"op":"add","path":"/spec/template/spec/containers/-","value":{
    "name":"log-sidecar",
    "image":"busybox:1.36",
    "command":["/bin/sh","-c","tail -f /var/log/webapp.log"],
    "volumeMounts":[{"name":"varlog","mountPath":"/var/log"}]
  }}
]'
kubectl rollout status deploy/webapp -n q03-sidecar
```

---

## Q4 — Resource Requests & Limits Matching Init + Main (`q04-resources`)
```bash
kubectl scale deploy api-worker -n q04-resources --replicas=0
kubectl patch deploy api-worker -n q04-resources --type='strategic' -p='{
  "spec":{"template":{"spec":{
    "initContainers":[{"name":"init-setup","resources":{"requests":{"cpu":"50m","memory":"64Mi"},"limits":{"cpu":"100m","memory":"128Mi"}}}],
    "containers":[{"name":"app","resources":{"requests":{"cpu":"50m","memory":"64Mi"},"limits":{"cpu":"100m","memory":"128Mi"}}}]
  }}}
}'
kubectl scale deploy api-worker -n q04-resources --replicas=3
kubectl rollout status deploy/api-worker -n q04-resources
```

---

## Q5 — HPA `autoscaling/v2` with Stabilization Window (`q05-hpa`)
```bash
kubectl apply -f - <<EOF
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web-hpa
  namespace: q05-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web-hpa
  minReplicas: 1
  maxReplicas: 4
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

## Q6 — CRD Inspection & Custom Resource (`q06-crds`)
```bash
kubectl get crd | grep mock.cert-manager.io > /tmp/exam/q06-crds.txt
kubectl explain certificate.spec.subject > /tmp/exam/q06-subject.txt

kubectl apply -f - <<EOF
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

---

## Q7 — PriorityClass & Deployment Patch (`q07-priority`)
```bash
kubectl create priorityclass q07-high-priority --value=999 --global-default=false
kubectl patch deploy busybox-logger -n q07-priority   -p '{"spec":{"template":{"spec":{"priorityClassName":"q07-high-priority"}}}}'
kubectl rollout status deploy/busybox-logger -n q07-priority
```

---

## Q8 — Least-Privilege NetworkPolicy (`q08-netpol`)
`policy-c.yaml` uses a single combined `from` entry (AND logic) targeting `app: backend` on TCP `80`:
```bash
kubectl apply -f /tmp/exam/q08-netpol/policy-c.yaml
```

---

## Q9 — Taints & Tolerations (`q09-taints`)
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

---

## Q10 — Gateway API Migration (`q10-gateway`)
```bash
kubectl apply -f - <<EOF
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

---

## Q11 — Ingress Routing (`q11-ingress`)
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: echo
  namespace: q11-ingress
spec:
  rules:
  - host: example.org
    http:
      paths:
      - path: /echo
        pathType: Prefix
        backend:
          service:
            name: echo-service
            port:
              number: 8080
EOF
```

---

## Q12 — Default StorageClass (`q12-sc`)
```bash
kubectl apply -f - <<EOF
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

---

## Q13 — NodePort Service Exposure (`q13-nodeport`)
```bash
kubectl patch deploy nodeport-deployment -n q13-nodeport -p '{
  "spec":{"template":{"spec":{"containers":[{"name":"nginx","ports":[{"name":"http","containerPort":80,"protocol":"TCP"}]}]}}}
}'

kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: nodeport-service
  namespace: q13-nodeport
spec:
  type: NodePort
  selector:
    app: nodeport-deployment
  ports:
  - port: 80
    targetPort: 80
    protocol: TCP
    nodePort: 30080
EOF
```

---

## Q14 — TLSv1.3-Only Nginx Config (`q14-tls`)
```bash
kubectl get cm nginx-config -n q14-tls -o yaml | sed 's/TLSv1.2 TLSv1.3;/TLSv1.3;/g' | kubectl apply -f -
kubectl rollout restart deploy/nginx-static -n q14-tls
kubectl rollout status deploy/nginx-static -n q14-tls
```

---

## Q15 — RBAC ServiceAccount + Role + RoleBinding (`q15-rbac`)
```bash
kubectl create sa dev-sa -n q15-rbac
kubectl apply -f - <<EOF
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
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: dev-pod-binding
  namespace: q15-rbac
subjects:
- kind: ServiceAccount
  name: dev-sa
  namespace: q15-rbac
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: pod-manager
EOF
```

---

## Q16 — Broken Deployment & Service Troubleshooting (`q16-troubleshoot`)
```bash
kubectl create cm payments-cfg -n q16-troubleshoot --from-literal=APP_ENV=prod
kubectl patch svc payments-svc -n q16-troubleshoot -p '{"spec":{"selector":{"app":"payments-api"}}}'
kubectl rollout status deploy/payments-api -n q16-troubleshoot
kubectl get endpoints payments-svc -n q16-troubleshoot
```
