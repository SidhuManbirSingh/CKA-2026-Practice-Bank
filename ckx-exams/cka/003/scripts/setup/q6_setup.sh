#!/bin/bash
set -e

kubectl create namespace q06-crds --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: certificates.mock.cert-manager.io
spec:
  group: mock.cert-manager.io
  names:
    kind: Certificate
    listKind: CertificateList
    plural: certificates
    singular: certificate
    shortNames: [mcert]
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              secretName:
                type: string
                description: Name of the Secret that will store the certificate.
              commonName:
                type: string
                description: Common name for the certificate.
              subject:
                type: object
                description: Full X.509 name specification for the certificate.
                properties:
                  organizations:
                    type: array
                    items:
                      type: string
                    description: Organizations to be used on the Certificate.
                  countries:
                    type: array
                    items:
                      type: string
                    description: Countries to be used on the Certificate.
---
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: issuers.mock.cert-manager.io
spec:
  group: mock.cert-manager.io
  names:
    kind: Issuer
    listKind: IssuerList
    plural: issuers
    singular: issuer
    shortNames: [missuer]
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              selfSigned:
                type: object
EOF

kubectl wait --for=condition=established --timeout=30s crd/certificates.mock.cert-manager.io
kubectl wait --for=condition=established --timeout=30s crd/issuers.mock.cert-manager.io

mkdir -p /tmp/exam
rm -f /tmp/exam/q06-crds.txt /tmp/exam/q06-subject.txt

echo "Setup completed for Q6 (q06-crds)"
