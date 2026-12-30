# `sandeep-2026` Source Audit & Question Catalog

- **Source directory:** `E:\cka-practice\sources\sandeep-2026`
- **Structure:** `README.md` + `concepts/` (12 topic guides) + `questions/` (`SETUP_README.md` + 18 labs across 17 directories, including `networkpolicy/question 2`)
- **Origin / style:** Exam-style hands-on labs authored for Killercoda CKA environments (`prep.sh` → solve manually → `check.sh`), branded `codegenitor` in several labs.

---

## Summary Table

| Metric | Count |
| --- | ---: |
| **Total Labs / Questions** | **18** |
| **`CKX-COMPATIBLE`** (pure `kubectl`/`helm` in k3d/KIND; some have minor local-env caveats noted) | **16** |
| **`NODE-SSH-ONLY`** (requires host SSH / OS files / `systemctl` / `crictl` / `/etc/kubernetes/manifests`) | **2** |
| Concept Guides (`concepts/*/README.md`) | 12 |

### Compatibility Breakdown by CKA Domain

| CKA Domain | Weight | Total Labs | `CKX-COMPATIBLE` | `NODE-SSH-ONLY` |
| --- | ---: | ---: | ---: | ---: |
| Cluster Architecture, Installation & Configuration | 25% | 4 | 3 (`crds`, `helm`, `hpa`*) | 1 (`cri-docker`) |
| Workloads & Scheduling | 15% | 4 | 4 (`priorityclass`, `resources`, `sidecar`, `taint-toleration`) | 0 |
| Services & Networking | 20% | 7 | 7 (`cni`, `gatewayapi`, `ingress`, `networkpolicy`, `networkpolicy/question 2`, `nodeport`, `tls`) | 0 |
| Storage | 10% | 2 | 2 (`pvc`, `storageclass`) | 0 |
| Troubleshooting | 30% | 1 | 0 | 1 (`troubleshooting`) |

*\*`hpa` technically maps to Workloads & Scheduling (`autoscaling/v2` HPA) in `prep.sh`/`check.sh`, though its `question.md` is mistakenly a duplicate of the CRDs prompt (see Repo Quality Findings below).*

---

## Quick Index of All 18 Labs

| # | Relative Path | Domain | Topic | Compatibility | Adaptation Notes |
| ---: | --- | --- | --- | --- | --- |
| 1 | `questions/cni` | Services & Networking | CNI & NetworkPolicy enforcement | `CKX-COMPATIBLE` | k3d/KIND usually ship with a CNI; Flannel alone does not enforce NetworkPolicy |
| 2 | `questions/crds` | Cluster Arch, Install & Config | CRDs (`cert-manager.io`) & `kubectl explain` | `CKX-COMPATIBLE` | Writes `~/resources.yaml` & `~/subject.yaml` |
| 3 | `questions/cri-docker` | Cluster Arch, Install & Config | `cri-dockerd` `.deb`, `systemd`, `sysctl` | `NODE-SSH-ONLY` | Requires `dpkg`, `systemctl`, `/etc/sysctl.d/k8s.conf` |
| 4 | `questions/gatewayapi` | Services & Networking | Ingress → Gateway API migration | `CKX-COMPATIBLE` | Installs Gateway API CRDs v1.1.0 + NGINX Gateway Fabric v1.4.0 if missing |
| 5 | `questions/helm` | Cluster Arch, Install & Config | Helm repo & `helm template` (no CRDs) | `CKX-COMPATIBLE` | Writes `/home/argo/argo_helm.yaml`; `prep.sh` has truncated final line `ech` |
| 6 | `questions/hpa` | Workloads & Scheduling | HPA `autoscaling/v2` + `scaleDown` behavior | `CKX-COMPATIBLE` | **`question.md` is wrong (copied from CRDs)**; real lab is in `prep.sh`/`check.sh` |
| 7 | `questions/ingress` | Services & Networking | Ingress routing (`example.org/echo`) | `CKX-COMPATIBLE` | Runtime `curl` check expects ingress controller + DNS/`/etc/hosts` |
| 8 | `questions/networkpolicy` | Services & Networking | Least-privilege NetworkPolicy (from scratch) | `CKX-COMPATIBLE` | Requires NetworkPolicy-enforcing CNI |
| 9 | `questions/networkpolicy/question 2` | Services & Networking | Least-privilege NetworkPolicy (choose YAML) | `CKX-COMPATIBLE` | `question.md` truncated (context only); full lab in `prep.sh`/`check.sh` |
| 10 | `questions/nodeport` | Services & Networking | Deployment `containerPort` + NodePort Service | `CKX-COMPATIBLE` | Direct `kubectl` |
| 11 | `questions/priorityclass` | Workloads & Scheduling | PriorityClass + Deployment patch | `CKX-COMPATIBLE` | Direct `kubectl` |
| 12 | `questions/pvc` | Storage | PVC binding + Deployment mount (MariaDB) | `CKX-COMPATIBLE` | Uses `hostPath: /mnt/mariadb-data` PV |
| 13 | `questions/resources` | Workloads & Scheduling | Scale to 0, matching init/main resources, scale to 3 | `CKX-COMPATIBLE` | Direct `kubectl` |
| 14 | `questions/sidecar` | Workloads & Scheduling | Sidecar container + shared `emptyDir` | `CKX-COMPATIBLE` | Direct `kubectl` |
| 15 | `questions/storageclass` | Storage | Default StorageClass (`local-path` provisioner) | `CKX-COMPATIBLE` | `prep.sh` assumes existing `local-path` SC (native to k3s/k3d) |
| 16 | `questions/taint-toleration` | Workloads & Scheduling | Node taint + Pod toleration & `nodeName` | `CKX-COMPATIBLE` | Hardcoded node name `node01` |
| 17 | `questions/tls` | Services & Networking | NGINX ConfigMap TLSv1.3-only + `/etc/hosts` | `CKX-COMPATIBLE` | Task 2 edits local `/etc/hosts` & curls ClusterIP (adapt for k3d/KIND) |
| 18 | `questions/troubleshooting` | Troubleshooting | Broken `kube-apiserver` static Pod (`:2380` → `:2379`) | `NODE-SSH-ONLY` | Requires `/etc/kubernetes/manifests/kube-apiserver.yaml` & `crictl` |

---

## Detailed Question Catalog

### 1. `questions/cni` — Container Network Interface (CNI)
- **Source path:** `questions/cni/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `cni`, `flannel`, `calico`, `networkpolicy`
- **Compatibility:** **`CKX-COMPATIBLE`** *(with caveat: k3d/KIND already include a CNI, and Flannel v0.26.1 by itself does not enforce NetworkPolicy without a policy controller)*
- **Prompt summary:** Install either **Flannel v0.26.1** (`https://github.com/flannel-io/flannel/releases/download/v0.26.1/kube-flannel.yml`) or **Calico v3.28.2** (`https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml`) using `kubectl`. CNI must support cross-node Pod communication and NetworkPolicy enforcement, with all CNI Pods `Running`.
- **Setup prerequisites (`prep.sh`):** Creates namespace `codegenitor-cni`, Deployment `echo` (`nginx:stable`, port `80`), Service `echo-svc` (`80 -> 80`), and busybox Pods `client-allowed` (`client=true, access=granted`) and `client-denied` (`client=true, access=blocked`).
- **Solution approach:** `kubectl apply -f <manifest-url>` and verify `kubectl get pods -n kube-system`.
- **Verification (`check.sh`):** Checks `kube-system` DaemonSets/Pods for `flannel`/`calico`/`canal`/`tigera`; applies NetworkPolicy `allow-only-granted-to-echo` in `codegenitor-cni`; verifies `client-allowed` can `wget http://echo-svc:80` and `client-denied` is blocked.

### 2. `questions/crds` — CRDs (`cert-manager`)
- **Source path:** `questions/crds/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Cluster Architecture, Installation & Configuration · `crd`, `kubectl-explain`, `cert-manager`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** (1) List all `cert-manager.io` CRDs using default `kubectl` output formatting and save to `~/resources.yaml`. (2) Extract `kubectl` documentation for the `subject` spec field of the `Certificate` CR and save to `~/subject.yaml`.
- **Setup prerequisites (`prep.sh`):** Removes old `~/resources.yaml`/`~/subject.yaml`; applies minimal placeholder CRDs `certificates.cert-manager.io` (with `spec.subject` schema including `organizations`, `countries`, `localities`, `provinces`, `streetAddresses`, `postalCodes`, `serialNumber`) and `issuers.cert-manager.io`.
- **Solution approach:**
  - `kubectl get crd | grep cert-manager.io > ~/resources.yaml`
  - `kubectl explain certificate.spec.subject --api-version=cert-manager.io/v1 > ~/subject.yaml`
- **Verification (`check.sh`):** Confirms both files exist and are non-empty; checks `~/resources.yaml` contains `certificates.cert-manager.io` and `issuers.cert-manager.io`; checks `~/subject.yaml` contains `certificate`, `subject`, and `organizations`.

### 3. `questions/cri-docker` — Configure `cri-dockerd`
- **Source path:** `questions/cri-docker/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Cluster Architecture, Installation & Configuration · `cri`, `cri-dockerd`, `systemd`, `sysctl`, `dpkg`
- **Compatibility:** **`NODE-SSH-ONLY`**
- **Prompt summary:** Install `/root/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb` via `dpkg`, enable and start `cri-docker` service, persist sysctl parameters in `/etc/sysctl.d/k8s.conf` (`net.bridge.bridge-nf-call-iptables = 1`, `net.ipv6.conf.all.forwarding = 1`, `net.ipv4.ip_forward = 1`, `net.netfilter.nf_conntrack_max = 131072`), and apply with `sysctl --system`. Do not reboot or reinstall Kubernetes.
- **Setup prerequisites (`prep.sh`):** Ensures `.deb` package exists at `/root/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb` (downloads from GitHub if missing), disables/stops `cri-docker`, removes `/etc/sysctl.d/k8s.conf`, and resets runtime sysctl values to non-compliant defaults.
- **Solution approach:** `dpkg -i /root/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb`, `systemctl enable --now cri-docker`, write `/etc/sysctl.d/k8s.conf`, `sysctl --system`.
- **Verification (`check.sh`):** Validates `dpkg -s cri-dockerd`, `systemctl is-enabled/is-active cri-docker`, `/etc/sysctl.d/k8s.conf` entries, and runtime `sysctl -n` values.

### 4. `questions/gatewayapi` — Gateway API Migration
- **Source path:** `questions/gatewayapi/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `gateway-api`, `ingress`, `httproute`, `tls`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** Migrate existing Ingress `web` (host `gateway.web.k8s.local`, TLS secret `web-tls`, backend `web-service:80`, path `/` `Prefix`) to Gateway API without modifying the Ingress or backend Service: (1) Create `Gateway` `web-gateway` using `gatewayClassName: nginx-class`, HTTPS listener on port `443`, hostname `gateway.web.k8s.local`, `tls.mode: Terminate`, `certificateRefs` → `Secret/web-tls`. (2) Create `HTTPRoute` `web-route` attached to `web-gateway`, hostname `gateway.web.k8s.local`, `PathPrefix /` → `web-service:80`.
- **Setup prerequisites (`prep.sh`):** Installs Gateway API CRDs v1.1.0 + NGINX Gateway Fabric v1.4.0 if `gateways` API resource missing; ensures `GatewayClass/nginx-class`; creates Deployment `web-app` (`nginx:1.25`), Service `web-service:80`, self-signed TLS Secret `web-tls`, and Ingress `web`.
- **Solution approach:** `kubectl get ingress web -o yaml` to inspect, then `kubectl apply` `Gateway` (`gateway.networking.k8s.io/v1`) and `HTTPRoute` (`gateway.networking.k8s.io/v1`).
- **Verification (`check.sh`):** Checks CRDs (`gateways`, `httproutes`), `GatewayClass/nginx-class`, intact `Ingress/web`, `Gateway/web-gateway` fields (`gatewayClassName`, `HTTPS`, `443`, hostname, `Terminate`, `web-tls`), warns if status not `Accepted`/`Programmed`, and verifies `HTTPRoute/web-route` `parentRefs`, `hostnames`, `PathPrefix /`, and `backendRefs` (`web-service:80`).

### 5. `questions/helm` — Argo CD Install (`helm template`, No CRDs)
- **Source path:** `questions/helm/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Cluster Architecture, Installation & Configuration · `helm`, `argocd`, `crds`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** Add the Argo CD Helm repo named `argo` (`https://argoproj.github.io/argo-helm`), render chart `argo/argo-cd` version `7.7.3` for namespace `argocd` with CRDs disabled (`crds.install=false`), and save the rendered YAML to `/home/argo/argo_helm.yaml`.
- **Setup prerequisites (`prep.sh`):** Creates `/home/argo`, creates namespace `argocd`, applies placeholder CRDs `applications.argoproj.io` and `appprojects.argoproj.io`. *(Note: final line of `prep.sh` is truncated to `ech`.)*
- **Solution approach:**
  - `helm repo add argo https://argoproj.github.io/argo-helm && helm repo update`
  - `helm template argocd argo/argo-cd --namespace argocd --version 7.7.3 --set crds.install=false > /home/argo/argo_helm.yaml`
- **Verification (`check.sh`):** Verifies `/home/argo/argo_helm.yaml` exists, `helm` repo `argo` points to `argoproj.github.io/argo-helm`, YAML targets `namespace: argocd`, no `CustomResourceDefinition` / `apiextensions.k8s.io` present, and Argo CD components appear. *(Cannot strictly confirm `--version 7.7.3` from YAML alone.)*

### 6. `questions/hpa` — HorizontalPodAutoscaler (`autoscaling/v2`)
- **Source path:** `questions/hpa/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Workloads & Scheduling · `hpa`, `autoscaling-v2`, `metrics-server`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** **⚠️ Repo defect:** `questions/hpa/question.md` is mistakenly a duplicate of the CRDs question (`cert-manager`). Based on `prep.sh` and `check.sh`, the actual task is: create an `autoscaling/v2` `HorizontalPodAutoscaler` named `apache-server` in namespace `autoscale` targeting Deployment `apache-deployment` (`apps/v1`), with `minReplicas: 1`, `maxReplicas: 4`, CPU target `Utilization` `averageUtilization: 50`, and `spec.behavior.scaleDown.stabilizationWindowSeconds: 30`.
- **Setup prerequisites (`prep.sh`):** Creates namespace `autoscale` and Deployment `apache-deployment` (`httpd:2.4`, port `80`, requests `100m`/`128Mi`, limits `200m`/`256Mi`). Warns if `metrics.k8s.io/v1beta1` is unavailable.
- **Solution approach:** Generate base YAML via `kubectl -n autoscale autoscale deploy apache-deployment --min=1 --max=4 --cpu-percent=50 --dry-run=client -o yaml`, rename to `apache-server`, add `spec.behavior.scaleDown.stabilizationWindowSeconds: 30`, and apply.
- **Verification (`check.sh`):** Strictly checks `apiVersion: autoscaling/v2`, `kind: HorizontalPodAutoscaler`, `scaleTargetRef` (`apps/v1`, `Deployment`, `apache-deployment`), `minReplicas: 1`, `maxReplicas: 4`, `metrics[0]` (`Resource`/`cpu`/`Utilization`/`50`), `scaleDown.stabilizationWindowSeconds: 30`, and Deployment CPU requests.

### 7. `questions/ingress` — Ingress Resource
- **Source path:** `questions/ingress/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `ingress`, `nodeport`
- **Compatibility:** **`CKX-COMPATIBLE`** *(caveat: runtime `curl` check requires an Ingress controller + `example.org` resolving to it)*
- **Prompt summary:** Create Ingress `echo` in namespace `echo-sound` routing `http://example.org/echo` (valid `pathType`, e.g. `Prefix`) to existing Service `echo-service` on port `8080`. Verify HTTP `200` via `curl -o /dev/null -s -w "%{http_code}\n" http://example.org/echo`.
- **Setup prerequisites (`prep.sh`):** Creates namespace `echo-sound`, Deployment `echo` (`hashicorp/http-echo:1.0`, 2 replicas, port `8080`), Service `echo-service` (`NodePort`, port `8080`, `nodePort: 30080`), removes any existing Ingress `echo`.
- **Solution approach:** Apply `networking.k8s.io/v1` `Ingress` `echo` in `echo-sound` with host `example.org`, path `/echo`, `pathType: Prefix`, backend `echo-service:8080`.
- **Verification (`check.sh`):** Validates namespace, Deployment, NodePort Service (`8080`), Ingress host/path/`pathType`/backend service & port, then runs `curl http://example.org/echo` expecting HTTP `200`.

### 8. `questions/networkpolicy` — NetworkPolicy (Least Privilege)
- **Source path:** `questions/networkpolicy/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `networkpolicy`, `least-privilege`
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires a CNI that enforces NetworkPolicy)*
- **Prompt summary:** Create a least-privilege `NetworkPolicy` named `frontend-to-backend` in namespace `backend` allowing `Ingress` only to Pods with `app=backend` from Pods with `app=frontend` in namespace `frontend` (`kubernetes.io/metadata.name: frontend`) on `TCP` port `8080`. Deny all other ingress; do not modify Deployments/Services.
- **Setup prerequisites (`prep.sh`):** Creates namespaces `frontend` and `backend`; Deployment `backend` (`hashicorp/http-echo:0.2.3`, port `8080`, `app=backend`) + Service `backend-svc:8080`; Deployment `frontend` (`curlimages/curl:8.5.0`, `app=frontend`).
- **Solution approach:** Apply `NetworkPolicy` `frontend-to-backend` in `backend` with combined `namespaceSelector` + `podSelector` in a single `from` entry (logical AND) and `ports: [{protocol: TCP, port: 8080}]`.
- **Verification (`check.sh`):** Validates policy spec (`Ingress`, `podSelector: app=backend`, `TCP:8080`, `namespaceSelector` `frontend`, `podSelector` `app=frontend`), spawns `fe-tester` (`frontend` ns) and `other-tester` (`default` ns), asserts `fe-tester` reaches `backend-svc.backend.svc.cluster.local:8080` and `other-tester` is blocked.

### 9. `questions/networkpolicy/question 2` — NetworkPolicy (Choose Pre-generated YAML)
- **Source path:** `questions/networkpolicy/question 2/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `networkpolicy`, `least-privilege`, `troubleshooting`
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires a CNI that enforces NetworkPolicy)*
- **Prompt summary:** `question.md` only contains context (12 lines, missing Tasks section). From `prep.sh`/`check.sh`: inspect existing Deployments/labels/ports and `deny-all-ingress`/`deny-all-egress` policies in `backend`, then choose and apply the single least-privilege candidate YAML from `~/netpol/` (`01` too permissive, `02` wrong port `9090`, **`03-allow-frontend-to-backend.yaml` correct**, `04` selects all pods `{}`) without deleting the deny-all policies.
- **Setup prerequisites (`prep.sh`):** Creates namespaces `frontend`, `backend`, `other` (labeled with `kubernetes.io/metadata.name`), Deployment/Service `backend` (`hashicorp/http-echo:1.0`, port `8080`), SA `frontend-sa` + Deployment `frontend` (`curlimages/curl:8.5.0`), Deployment `other-client` in `other`, `deny-all-ingress` and `deny-all-egress` in `backend`, and 4 candidate YAMLs in `~/netpol/`.
- **Solution approach:** `kubectl apply -f ~/netpol/03-allow-frontend-to-backend.yaml`.
- **Verification (`check.sh`):** Ensures `deny-all-ingress`/`deny-all-egress` remain; validates at least one additional policy matches `app: backend` (not `{}`), `kubernetes.io/metadata.name: frontend`, `app: frontend`, `port: 8080`; tests `frontend` → `backend:8080` returns `backend-ok` and `other` → `backend:8080` is blocked.

### 10. `questions/nodeport` — NodePort Service Exposure
- **Source path:** `questions/nodeport/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `service`, `nodeport`, `deployment`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** Update existing Deployment `nodeport-deployment` in `default` namespace to expose `containerPort: 80` (`protocol: TCP`), and create Service `nodeport-service` of type `NodePort` exposing port `80`/`TCP` routing to its Pods. Do not rename the Deployment or change its namespace.
- **Setup prerequisites (`prep.sh`):** Creates Deployment `nodeport-deployment` (`nginx:stable`, 1 replica, `ports` omitted) in `default`; deletes `nodeport-service` if present.
- **Solution approach:** Patch/edit `nodeport-deployment` to add `ports: [{containerPort: 80, protocol: TCP}]`, then `kubectl expose deploy nodeport-deployment --name=nodeport-service --type=NodePort --port=80 --target-port=80 --protocol=TCP`.
- **Verification (`check.sh`):** Verifies Deployment exposes `80/TCP` and is ready, Service `nodeport-service` is `NodePort` on `80/TCP` with an assigned `nodePort`, has selector `app`, and has ≥1 Endpoint.

### 11. `questions/priorityclass` — PriorityClass
- **Source path:** `questions/priorityclass/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Workloads & Scheduling · `priorityclass`, `scheduling`, `preemption`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** Create a user-defined `PriorityClass` named `high-priority` whose `value` is **1 less** than the highest existing user-defined `PriorityClass` (ignoring `system-*`). Patch Deployment `busybox-logger` in namespace `priority` so its Pods use `high-priority`.
- **Setup prerequisites (`prep.sh`):** Creates namespace `priority`, user PriorityClasses `low-priority` (`500`) and `medium-priority` (`1000`), and Deployment `busybox-logger` (`busybox:1.36`).
- **Solution approach:** Inspect `kubectl get priorityclass`, create `high-priority` with `value: 999`, `globalDefault: false`, and patch `busybox-logger` with `/spec/template/spec/priorityClassName: high-priority`.
- **Verification (`check.sh`):** Dynamically computes `highest_user_defined - 1`, asserts `PriorityClass/high-priority` matches, checks Deployment template and all running Pods carry `priorityClassName: high-priority`.

### 12. `questions/pvc` — PersistentVolumeClaim (MariaDB)
- **Source path:** `questions/pvc/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Storage · `pv`, `pvc`, `deployment`, `mariadb`
- **Compatibility:** **`CKX-COMPATIBLE`** *(uses `hostPath: /mnt/mariadb-data` PV, works in single-node k3d/KIND)*
- **Prompt summary:** Create PVC `mariadb` in namespace `mariadb` (`ReadWriteOnce`, `250Mi`) to bind to the existing retained PV. Edit `~/mariadb-deploy.yaml` to mount the PVC at `/var/lib/mysql`, apply it, and verify the Deployment is running.
- **Setup prerequisites (`prep.sh`):** Creates namespace `mariadb`, PV `mariadb-pv` (`250Mi`, `ReadWriteOnce`, `Retain`, `hostPath: /mnt/mariadb-data`), writes `~/mariadb-deploy.yaml` (`mariadb:10.6`, port `3306`, no PVC), and applies the initial Deployment.
- **Solution approach:** Create PVC `mariadb` (`250Mi`, `ReadWriteOnce`), add `volumes` + `volumeMounts` (`/var/lib/mysql`) to `~/mariadb-deploy.yaml`, run `kubectl apply -f ~/mariadb-deploy.yaml`.
- **Verification (`check.sh`):** Verifies PVC `mariadb` exists, `ReadWriteOnce`, `250Mi`, `status.phase == Bound`, Deployment references `claimName: mariadb`, and `readyReplicas >= 1`.

### 13. `questions/resources` — Pod Resource Requests and Limits
- **Source path:** `questions/resources/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Workloads & Scheduling · `resources`, `requests`, `limits`, `init-containers`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** Scale Deployment `wordpress` (namespace `default`, 3 replicas, 1 `initContainer` + 1 main container) down to `0`, add identical CPU and memory requests and limits to **both** the `initContainer` and main container, and scale back up to `3`.
- **Setup prerequisites (`prep.sh`):** Creates Deployment `wordpress` (`replicas: 3`) with `init-setup` (`busybox:1.36`) and `wordpress` (`nginx:1.27`, port `80`), no resources set.
- **Solution approach:** `kubectl scale deploy wordpress --replicas=0`, `kubectl edit deploy wordpress` (e.g., requests `cpu: 200m, memory: 256Mi`, limits `cpu: 300m, memory: 384Mi` on both containers), `kubectl scale deploy wordpress --replicas=3`.
- **Verification (`check.sh`):** Confirms `replicas == 3` and `readyReplicas == 3`, both `initContainers[0]` and `containers[0]` have CPU/memory requests & limits set, and values match **exactly** (`init == main`).

### 14. `questions/sidecar` — Sidecar Container
- **Source path:** `questions/sidecar/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Workloads & Scheduling · `sidecar`, `multi-container`, `emptydir`, `logging`
- **Compatibility:** **`CKX-COMPATIBLE`**
- **Prompt summary:** Update existing Deployment `wordpress` (`default`) without recreating it: add a shared volume mounted at `/var/log` on both containers, and add a regular (non-init) container named `sidecar` using image `busybox:stable` running `/bin/sh -c "tail -f /var/log/wordpress.log"`.
- **Setup prerequisites (`prep.sh`):** Creates Deployment `wordpress` (`busybox:stable`) writing lines every 2s to `/var/log/wordpress.log` (no shared volume yet).
- **Solution approach:** `kubectl edit deploy wordpress`, add `volumes: [{name: varlog, emptyDir: {}}]`, mount `/var/log` on both `wordpress` and new `sidecar` container.
- **Verification (`check.sh`):** Checks rollout success, ensures `sidecar` is NOT in `initContainers`, checks `wordpress` + `sidecar` containers exist, `sidecar` image is `busybox:stable`, command contains `tail` and `/var/log/wordpress.log`, both mount the same volume at `/var/log`, and writes a unique marker line to confirm `kubectl logs -c sidecar` outputs it.

### 15. `questions/storageclass` — Default StorageClass
- **Source path:** `questions/storageclass/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Storage · `storageclass`, `dynamic-provisioning`, `local-path`
- **Compatibility:** **`CKX-COMPATIBLE`** *(expects `local-path` SC to already exist; native to k3s/k3d, pre-create in KIND)*
- **Prompt summary:** Create cluster-scoped `StorageClass` `local-codegenitor` with provisioner `rancher.io/local-path` and `volumeBindingMode: WaitForFirstConsumer`, and make it the **only** default StorageClass (unmark existing `local-path`). Do not modify existing Deployments/PVCs/PVs.
- **Setup prerequisites (`prep.sh`):** Deletes `local-codegenitor` if present, asserts `local-path` SC exists, sets `local-path` as the sole default SC via `storageclass.kubernetes.io/is-default-class: "true"`.
- **Solution approach:** Apply `StorageClass/local-codegenitor` with default annotation `true`, then remove the annotation from `local-path` (`kubectl annotate sc local-path storageclass.kubernetes.io/is-default-class-`).
- **Verification (`check.sh`):** Checks `provisioner == rancher.io/local-path`, `volumeBindingMode == WaitForFirstConsumer`, `local-codegenitor` has default annotation `"true"`, `local-path` does not, and exactly 1 default SC exists in the cluster.

### 16. `questions/taint-toleration` — Taints & Tolerations
- **Source path:** `questions/taint-toleration/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Workloads & Scheduling · `taints`, `tolerations`, `scheduling`
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires a worker node named `node01`, or parameterize node name for k3d/KIND)*
- **Prompt summary:** Taint node `node01` with `IT=codegenitor:NoSchedule`. Create Pod `taint-test` in `default` (`busybox:stable`, command `sleep 3600`) with a matching toleration and scheduled onto `node01`.
- **Setup prerequisites (`prep.sh`):** Verifies node `node01` exists, deletes Pod `taint-test` and removes taint `IT=codegenitor:NoSchedule` if present.
- **Solution approach:** `kubectl taint node node01 IT=codegenitor:NoSchedule` and apply Pod `taint-test` with `nodeName: node01` and matching `Equal` toleration.
- **Verification (`check.sh`):** Checks taint on `node01`, Pod `taint-test` exists, `spec.nodeName == node01`, `status.phase == Running`, and `spec.tolerations` matches `IT=codegenitor:NoSchedule`.

### 17. `questions/tls` — TLS Configuration (NGINX + ConfigMap)
- **Source path:** `questions/tls/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Services & Networking · `tls`, `configmap`, `nginx`, `secret`
- **Compatibility:** **`CKX-COMPATIBLE`** *(minor caveat: Task 2 appends Service ClusterIP for `codegenitor.k8s.local` to local `/etc/hosts` and curls it — in k3d/KIND, ClusterIP is not directly host-routable, so verify from an in-cluster curl pod or adapt)*
- **Prompt summary:** Update ConfigMap `nginx-config` in namespace `nginx-static` so NGINX allows **TLSv1.3 only** (remove `TLSv1.2`), restart Deployment `nginx-static`, add `nginx-static` Service ClusterIP to `/etc/hosts` as `codegenitor.k8s.local`, and verify `--tls-max 1.2` fails while `--tlsv1.3` succeeds.
- **Setup prerequisites (`prep.sh`):** Creates namespace `nginx-static`, self-signed Secret `nginx-tls`, ConfigMap `nginx-config` (`ssl_protocols TLSv1.2 TLSv1.3;`), Deployment `nginx-static` (`nginx:stable`, port `443`), and ClusterIP Service `nginx-static:443`.
- **Solution approach:** Edit ConfigMap `nginx-config` → `ssl_protocols TLSv1.3;`, `kubectl -n nginx-static rollout restart deploy/nginx-static`, add `<SVC_IP> codegenitor.k8s.local` to `/etc/hosts`, test with `curl`.
- **Verification (`check.sh`):** Checks `nginx.conf` (ignoring comments) has `ssl_protocols` with `TLSv1.3` and without `TLSv1.2`, checks `/etc/hosts` mapping, confirms `curl --tls-max 1.2` fails and `curl --tlsv1.3` succeeds.

### 18. `questions/troubleshooting` — Control Plane (`kube-apiserver` / `etcd` port)
- **Source path:** `questions/troubleshooting/` (`question.md`, `prep.sh`, `check.sh`)
- **Domain & tags:** Troubleshooting · `control-plane`, `kube-apiserver`, `static-pod`, `etcd`, `crictl`
- **Compatibility:** **`NODE-SSH-ONLY`**
- **Prompt summary:** After a cluster migration, `kube-apiserver` fails to start because `--etcd-servers` points to the etcd peer port `2380` instead of client port `2379`. Fix `/etc/kubernetes/manifests/kube-apiserver.yaml` on the control plane node and verify cluster health.
- **Setup prerequisites (`prep.sh`):** Backs up `/etc/kubernetes/manifests/kube-apiserver.yaml` to `.bak`, runs `sed -i 's/:2379/:2380/g'` to break the API server.
- **Solution approach:** Inspect `crictl ps` / `crictl logs`, edit `/etc/kubernetes/manifests/kube-apiserver.yaml` to change `:2380` → `:2379`, wait for kubelet to reload the static Pod, verify `kubectl get nodes`.
- **Verification (`check.sh`):** Checks `--etcd-servers=.*:2379` is present and `:2380` is absent in the manifest, checks `crictl ps | grep -q kube-apiserver`, and runs `kubectl get nodes`.

---

## `concepts/` Inventory (12 Guides)

| Directory | Size (bytes) | Notable Topics Covered |
| --- | ---: | --- |
| `concepts/architecture/README.md` | 4,459 | Control plane & worker components, API discovery, cluster info commands |
| `concepts/cni/README.md` | 13,841 | CNI workflow, IPAM, veth pairs, Pod CIDR, CNI plugins & troubleshooting |
| `concepts/config/README.md` | 26,594 | ConfigMaps, Secrets, projected volumes, Downward API, immutability |
| `concepts/control-plane/README.md` | 20,037 | `kube-apiserver` request flow, flags, `etcd`, `kube-scheduler`, troubleshooting |
| `concepts/etcd/README.md` | 24,917 | Architecture, Raft consensus, leader election, quorum, backup/restore |
| `concepts/networking/README.md` | 28,667 | Pod networking, Services (ClusterIP/NodePort/LB/Headless), DNS, NetworkPolicy, Ingress/Gateway API |
| `concepts/scheduling/README.md` | 28,410 | Scheduler workflow, node/pod affinity, taints/tolerations, PriorityClass, topology spread |
| `concepts/security/README.md` | 31,351 | AuthN/AuthZ, RBAC, ServiceAccounts, SecurityContexts, capabilities, Pod Security Standards |
| `concepts/storage/README.md` | 30,538 | Volumes, PV/PVC binding, StorageClasses, dynamic provisioning, access/reclaim modes |
| `concepts/troubleshooting/README.md` | 20,798 | Methodology, control-plane (`apiserver`/`scheduler`/`controller-manager`), `etcd` troubleshooting |
| `concepts/worker-node/README.md` | 24,036 | **⚠️ Misplaced content:** Heading & TOC are actually `# Kubernetes Workloads` (duplicate/misnamed) |
| `concepts/workloads/README.md` | 18,715 | Pods, multi-container/init, ReplicaSets, Deployments, StatefulSets, DaemonSets, Jobs/CronJobs, probes, resources |

---

## Repo Quality & Audit Findings

1. **`questions/hpa/question.md` is incorrect:** Contains a duplicated CRDs (`cert-manager`) prompt instead of the HPA prompt. Rely on `prep.sh` and `check.sh` when importing into the practice bank.
2. **`questions/networkpolicy/question 2/question.md` is incomplete:** Only 12 lines of context; actual instructions are inside `prep.sh` and `check.sh`. Also note the directory name contains a space (`question 2`).
3. **`questions/helm/prep.sh` syntax typo:** Final line is truncated to `ech` (causes `command not found` at exit under `set -euo pipefail`).
4. **`concepts/worker-node/README.md` mismatch:** Contains `# Kubernetes Workloads` notes instead of worker-node/kubelet/CRI internals.
5. **Killercoda/host assumptions:** Several `CKX-COMPATIBLE` labs assume Killercoda defaults (`node01`, `local-path` SC, `example.org` routing, host `/etc/hosts` reaching Service ClusterIP). Easy to parameterize/adapt for k3d/KIND.
