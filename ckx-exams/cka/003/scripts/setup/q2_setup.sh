#!/bin/bash
set -e

kubectl create namespace q02-argocd-helm --dry-run=client -o yaml | kubectl apply -f -

# Pre-create lightweight mock Argo CD CRDs (no heavy operator install)
cat <<EOF | kubectl apply -f -
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: applications.argoproj.io
spec:
  group: argoproj.io
  names:
    kind: Application
    listKind: ApplicationList
    plural: applications
    singular: application
    shortNames: [app]
  scope: Namespaced
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            x-kubernetes-preserve-unknown-fields: true
---
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: appprojects.argoproj.io
spec:
  group: argoproj.io
  names:
    kind: AppProject
    listKind: AppProjectList
    plural: appprojects
    singular: appproject
  scope: Namespaced
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            x-kubernetes-preserve-unknown-fields: true
EOF

# Create a self-contained local Helm chart (offline-friendly)
CHART_DIR="/tmp/exam/charts/argocd-lite"
rm -rf "$CHART_DIR"
mkdir -p "$CHART_DIR/templates"

cat <<EOF > "$CHART_DIR/Chart.yaml"
apiVersion: v2
name: argocd-lite
description: Lightweight offline Argo CD manifest chart for CKA practice
type: application
version: 7.7.3
appVersion: "2.13.0"
EOF

cat <<EOF > "$CHART_DIR/values.yaml"
crds:
  install: true
replicaCount: 1
image:
  repository: nginx
  tag: "1.27-alpine"
EOF

cat <<'EOF' > "$CHART_DIR/templates/crds.yaml"
{{- if .Values.crds.install }}
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: applicationsets.argoproj.io
spec:
  group: argoproj.io
  names:
    kind: ApplicationSet
    plural: applicationsets
    singular: applicationset
  scope: Namespaced
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
{{- end }}
EOF

cat <<'EOF' > "$CHART_DIR/templates/server-config.yaml"
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-cm
  namespace: {{ .Release.Namespace }}
data:
  server.insecure: "true"
  chart.version: "{{ .Chart.Version }}"
EOF

cat <<'EOF' > "$CHART_DIR/templates/server-deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-server
  namespace: {{ .Release.Namespace }}
  labels:
    app.kubernetes.io/name: argocd-server
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app.kubernetes.io/name: argocd-server
  template:
    metadata:
      labels:
        app.kubernetes.io/name: argocd-server
    spec:
      containers:
      - name: argocd-server
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports:
        - containerPort: 80
EOF

echo "Setup completed for Q2 (q02-argocd-helm)"
