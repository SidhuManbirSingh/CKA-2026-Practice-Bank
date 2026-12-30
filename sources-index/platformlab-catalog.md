# Platformlab CKA Repository Catalog

> **Source Repository:** `E:\cka-practice\sources\platformlab` (`theplatformlab/CKA-Certified-Kubernetes-Administrator`)
> **Lab Baseline:** Kubernetes v1.35 (exam docs reference v1.37)
> **Scope Audited:** `exercises/` (34 labs), `mock-exams/` (2 × 15 questions + kind lab specs), `troubleshooting/README.md` (16 symptom playbooks), `DOMAINS.md`, and `README.md`.

---

## Compatibility Summary by Domain

- **`CKX-COMPATIBLE`**: Runs purely via `kubectl` / `helm` inside a KIND/k3d cluster (footnotes mark scenarios requiring optional cluster add-ons such as Calico/Cilium for NetworkPolicy, `metrics-server`, an Ingress/Gateway controller, dynamic StorageClass, or a multi-node KIND/k3d topology).
- **`NODE-SSH-ONLY`**: Requires SSH / host-level access to a node for `kubeadm`, `systemd` (`kubelet`, `cri-dockerd`), `/etc/kubernetes/manifests/`, host `etcd` files, audit logs, or `cri-dockerd` installation.

| CKA Domain | Exercises (CKX / SSH) | Mock Exam 01 (CKX / SSH) | Mock Exam 02 (CKX / SSH) | Troubleshooting Playbook (CKX / SSH) | Total `CKX-COMPATIBLE` | Total `NODE-SSH-ONLY` | Grand Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Storage (10%)** | 2 / 0 | 1 / 0 | 1 / 0 | 0 / 0 | **4** | **0** | **4** |
| **Troubleshooting (30%)** | 1 / 2 | 1 / 2 | 0 / 1 | 13 / 3 | **15** | **8** | **23** |
| **Workloads & Scheduling (15%)** | 11 / 1 | 6 / 0 | 9 / 0 | 0 / 0 | **26** | **1** | **27** |
| **Cluster Architecture, Installation & Configuration (25%)** | 7 / 3 | 2 / 0 | 1 / 1 | 0 / 0 | **10** | **4** | **14** |
| **Services & Networking (20%)** | 6 / 0 | 3 / 0 | 2 / 0 | 0 / 0 | **11** | **0** | **11** |
| **Supplemental (Application TLS)** | 1 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **1** | **0** | **1** |
| **TOTAL** | **28 / 6** | **13 / 2** | **13 / 2** | **13 / 3** | **67** | **13** | **80** |

> **Notable Source Discrepancies Found During Audit:**
> - `README.md` badge/tree says 32 exercises, while `exercises/` actually contains **34** (`01`–`34`).
> - `exercises/18-cri-dockerd-setup` and `exercises/26-cri-dockerd-setup` duplicate the same supplemental topic (binary install vs `.deb` install).
> - `exercises/01-pod-basics` specifies `nginx:1.27` in the task/YAML and `nginx:1.28` in the `kubectl run` line; `exercises/02-multi-container-pod` specifies `busybox:1.36` in task and `busybox:1.37` in solution.
> - `mock-exams/MOCK-EXAM-01-SOLUTIONS.md` Q6 manifest does **not** match the Q6 prompt (wrong ports/labels, flagged by `mock-exams/mock-1/lab/README.md`).
> - `exercises/27-cni-tigera-install` contains a stray `pointerSize: Felix` line at the root of the `Installation` CR YAML.
> - `exercises/20-pod-security-standards` verify snippet sets `enforce=restricted` on `exercise-20-audit` instead of audit-only.
> - `exercises/10-static-pod` is classified under Workloads & Scheduling in `DOMAINS.md` / `exercises/README.md` (requires node filesystem access).

---

## Part 1: Exercises (`exercises/01`–`34`)

### Ex 01 — Pod Basics
- **Source:** `exercises/01-pod-basics/README.md`
- **Domain & Tags:** Workloads & Scheduling | `pod`, `labels`, `resources`, `namespace`
- **Task Requirements:**
  - Create namespace `exercise-01`.
  - Create Pod `web` in `exercise-01`: image `nginx:1.27`, labels `app=web,tier=frontend`, requests `64Mi` memory / `100m` CPU, limits `128Mi` memory / `250m` CPU.
  - Verify Running & get IP with `-o wide`.
  - Add label `version=v1` and remove label `tier`.
- **Solution Approach:** `kubectl create ns exercise-01`; `kubectl run web -n exercise-01 --image=nginx:1.27 --labels=app=web,tier=frontend --dry-run=client -o yaml > pod.yaml`, edit to add `resources.requests/limits`, `kubectl apply -f pod.yaml`; `kubectl label pod web -n exercise-01 version=v1`; `kubectl label pod web -n exercise-01 tier-`.
- **Verification Idea:** Check `status.phase == Running`, container image, `resources.requests`/`limits`, and final labels `app=web,version=v1` with `tier` absent.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 02 — Multi-Container Pod (Native Sidecar Logging)
- **Source:** `exercises/02-multi-container-pod/README.md`
- **Domain & Tags:** Workloads & Scheduling | `pod`, `sidecar`, `initContainers`, `emptyDir`, `logging`
- **Task Requirements:**
  - Create namespace `exercise-02`.
  - Create Pod `logger` in `exercise-02` with `emptyDir` volume `log-volume` mounted at `/var/log/app`.
  - Native sidecar in `initContainers`: name `log-agent`, image `busybox:1.36` (solution uses `1.37`), `restartPolicy: Always`, command `tail -F /var/log/app/app.log`.
  - Main container: name `app`, image `busybox:1.36`, appends timestamped lines to `/var/log/app/app.log` every 3s.
- **Solution Approach:** Apply Pod manifest with `log-agent` under `spec.initContainers` (`restartPolicy: Always`) and `app` under `spec.containers`, sharing `emptyDir` volume `log-volume`.
- **Verification Idea:** Verify `READY 2/2`, `initContainers[0].restartPolicy == Always`, and `kubectl logs logger -n exercise-02 -c log-agent` contains `"app running"`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 03 — ConfigMap and Secret
- **Source:** `exercises/03-configmap-secret/README.md`
- **Domain & Tags:** Workloads & Scheduling | `configmap`, `secret`, `envFrom`, `volumeMount`
- **Task Requirements:**
  - Create namespace `exercise-03`.
  - Create ConfigMap `app-config`: `APP_MODE=production`, `LOG_LEVEL=debug`.
  - Create Secret `db-creds`: `DB_USER=admin`, `DB_PASS=s3cretP@ss`.
  - Create Pod `app` (`busybox:1.36`, `sleep 3600`) loading both via `envFrom` and mounting `app-config` at `/etc/config`.
- **Solution Approach:** `kubectl create configmap` & `kubectl create secret generic` with `--from-literal`; apply Pod YAML with `envFrom` (`configMapRef` + `secretRef`) and `configMap` volume mounted at `/etc/config`.
- **Verification Idea:** Verify Pod Running, `kubectl exec app -n exercise-03 -- env` contains the 4 keys with expected values, and `cat /etc/config/APP_MODE` outputs `production`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 04 — RBAC
- **Source:** `exercises/04-rbac/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `rbac`, `serviceaccount`, `role`, `rolebinding`, `clusterrole`, `clusterrolebinding`
- **Task Requirements:**
  - Create namespace `exercise-04` and ServiceAccount `dev-sa`.
  - Create Role `pod-manager` in `exercise-04`: `get,list,watch,create,delete` on `pods`; `get,list` on `services` (core API group `""`).
  - Bind via RoleBinding `dev-pod-access` to `dev-sa`.
  - Create ClusterRole `node-viewer` (`get,list` on `nodes`) and ClusterRoleBinding `dev-node-access` to `dev-sa`.
  - Test permissions including negative checks (`default` ns pods, `services` delete, `deployments` delete).
- **Solution Approach:** `kubectl create sa`, `kubectl apply` Role YAML (separate rules per resource), `kubectl create rolebinding`, `kubectl create clusterrole`, `kubectl create clusterrolebinding`.
- **Verification Idea:** Run `kubectl auth can-i` assertions with `--as=system:serviceaccount:exercise-04:dev-sa` (`yes` for list pods in `exercise-04` and list nodes; `no` for list pods in `default`, delete services/deployments in `exercise-04`).
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 05 — NetworkPolicy (Basics + DNS Egress)
- **Source:** `exercises/05-networkpolicy/README.md`
- **Domain & Tags:** Services & Networking | `networkpolicy`, `ingress`, `egress`, `dns`
- **Task Requirements:**
  - Namespace `exercise-05` with Pods `frontend` (`role=frontend`, `busybox:1.36`), `backend` (`role=backend`, `nginx:1.27`), `attacker` (`role=attacker`, `busybox:1.36`).
  - Create NetworkPolicy `backend-policy` selecting `role=backend`, `policyTypes: [Ingress, Egress]`.
  - Allow ingress only from `role=frontend` on TCP 80; allow egress to `kube-system` (`kubernetes.io/metadata.name: kube-system`) + `k8s-app: kube-dns` on UDP/TCP 53.
- **Solution Approach:** Apply `networking.k8s.io/v1` NetworkPolicy with combined `namespaceSelector` + `podSelector` in a single egress peer for DNS.
- **Verification Idea:** Confirm `frontend` can `wget` backend IP and run `nslookup kubernetes.default.svc.cluster.local`, while `attacker` times out reaching backend IP.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires NetworkPolicy-enforcing CNI such as Calico/Cilium)*

### Ex 06 — Deployment Rolling Update and Rollback
- **Source:** `exercises/06-deployment-rollout/README.md`
- **Domain & Tags:** Workloads & Scheduling | `deployment`, `rollout`, `rollback`, `change-cause`
- **Task Requirements:**
  - Namespace `exercise-06`.
  - Deployment `webapp`: 3 replicas, `nginx:1.28`, `RollingUpdate` (`maxSurge: 1`, `maxUnavailable: 0`), annotate `kubernetes.io/change-cause`.
  - Update image to `nginx:1.29`, update `change-cause` with `--overwrite`, inspect history, then rollback to `nginx:1.28`.
- **Solution Approach:** `kubectl create deployment --dry-run=client -o yaml`, add strategy, apply, `kubectl annotate`, `kubectl set image`, `kubectl annotate --overwrite`, `kubectl rollout status/history/undo`.
- **Verification Idea:** Verify `replicas == 3`, `availableReplicas == 3`, `strategy.rollingUpdate` matches, rollout history has >=2 revisions, and current image is `nginx:1.28`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 07 — StatefulSet Deployment
- **Source:** `exercises/07-statefulset/README.md`
- **Domain & Tags:** Workloads & Scheduling | `statefulset`, `headless-service`, `volumeClaimTemplates`, `dns`
- **Task Requirements:**
  - Headless Service `mysql` (`clusterIP: None`, port `3306`, selector `app: mysql`).
  - StatefulSet `mysql` (`serviceName: mysql`, 3 replicas, `nginx:1.28`, `containerPort: 3306`, `volumeClaimTemplates` `data` `1Gi` `ReadWriteOnce` mounted at `/data`).
  - Verify ordered startup, DNS `mysql-0.mysql.default.svc.cluster.local`, pod respawn with same identity/PVC, scale up/down, and PVC persistence after StatefulSet deletion.
- **Solution Approach:** Apply headless Service and StatefulSet YAML; test DNS via busybox; scale with `kubectl scale statefulset mysql`.
- **Verification Idea:** Check `svc/mysql` has `clusterIP: None`, `sts/mysql` `readyReplicas == 3`, 3 PVCs `data-mysql-{0,1,2}` Bound, and DNS resolves `mysql-0.mysql.default.svc.cluster.local`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires default StorageClass or static PVs)*

### Ex 08 — Node Drain and Cordon
- **Source:** `exercises/08-node-drain-cordon/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `node`, `cordon`, `drain`, `uncordon`, `scheduling`
- **Task Requirements:**
  - Cordon a worker node (`SchedulingDisabled`).
  - Create Deployment `drain-test` (`nginx:1.27`, 3 replicas) and observe placement.
  - Drain worker with `--ignore-daemonsets --delete-emptydir-data`.
  - Uncordon worker, scale `drain-test` to 6 replicas, verify pods schedule back on it.
- **Solution Approach:** `kubectl cordon <worker>`, `kubectl create deployment`, `kubectl drain <worker> --ignore-daemonsets --delete-emptydir-data`, `kubectl uncordon <worker>`, `kubectl scale deployment drain-test --replicas=6`.
- **Verification Idea:** Check node `spec.unschedulable` transitions `true` -> `false`, non-DaemonSet pods evacuated after drain, and 6 ready replicas spread after uncordon.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires multi-node KIND/k3d cluster)*

### Ex 09 — kubeadm Cluster Upgrade
- **Source:** `exercises/09-kubeadm-upgrade/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `kubeadm`, `upgrade`, `kubelet`, `kubectl`, `systemd`
- **Task Requirements:**
  - Check current version (`kubectl get nodes`, `kubeadm version`).
  - Upgrade control plane: unhold/install `kubeadm=1.35.0-1.1`, `kubeadm upgrade plan`, `kubeadm upgrade apply v1.35.0`, upgrade `kubelet`/`kubectl`, `systemctl daemon-reload && systemctl restart kubelet`.
  - Upgrade worker: drain, SSH, upgrade packages, `kubeadm upgrade node`, `daemon-reload` + restart `kubelet`, uncordon.
- **Solution Approach:** Exact kubeadm sequential upgrade on apt-based control-plane and worker VMs.
- **Verification Idea:** `kubectl get nodes` shows target version `v1.35.0` and Ready on all nodes; `kubeadm`/`kubelet`/`kubectl` versions match.
- **Compatibility:** **`NODE-SSH-ONLY`**

### Ex 10 — Static Pod
- **Source:** `exercises/10-static-pod/README.md`
- **Domain & Tags:** Workloads & Scheduling | `static-pod`, `kubelet`, `manifests`
- **Task Requirements:**
  - Check `staticPodPath` in `/var/lib/kubelet/config.yaml` (usually `/etc/kubernetes/manifests`).
  - Create `static-web.yaml` Pod (`static-web`, `nginx:1.27`, port `80`).
  - Confirm `static-web-<node>` appears, observe `kubectl delete` recreates it, then remove manifest file to delete.
- **Solution Approach:** Write manifest directly to `/etc/kubernetes/manifests/static-web.yaml` via SSH/sudo; delete by removing the file.
- **Verification Idea:** `kubectl get pods -A` shows `static-web-<node>` with `ownerReferences[0].kind == Node` while manifest exists, and absent after removal.
- **Compatibility:** **`NODE-SSH-ONLY`**

### Ex 11 — Troubleshoot Cluster Components
- **Source:** `exercises/11-troubleshoot-cluster/README.md`
- **Domain & Tags:** Troubleshooting | `kubelet`, `coredns`, `kube-proxy`, `audit-logs`, `systemd`
- **Task Requirements:**
  - Scenario A: Worker node NotReady due to stopped `kubelet`; diagnose via `journalctl -u kubelet`, restart.
  - Scenario B: CoreDNS not resolving; check pods, logs, ConfigMap, `kube-dns` endpoints.
  - Scenario C: `kube-proxy` DaemonSet, pods, logs, ConfigMap, node iptables.
  - Scenario D: Locate API server audit log config in `/etc/kubernetes/manifests/kube-apiserver.yaml` and inspect JSON audit logs with `jq` for failed auth / RBAC denials / deletions.
- **Solution Approach:** SSH to worker/control-plane for `systemctl`/`journalctl`/audit logs; `kubectl` for CoreDNS & `kube-proxy`.
- **Verification Idea:** All nodes Ready, `nslookup kubernetes` succeeds from test pod, `kube-dns` has endpoints, `kube-proxy` running (if applicable), audit log query matches target events.
- **Compatibility:** **`NODE-SSH-ONLY`** *(Scenarios B & C are `kubectl`-compatible; A & D require node SSH/systemd/host files)*

### Ex 12 — Storage: PV, PVC, and StorageClass
- **Source:** `exercises/12-storage-pv-pvc/README.md`
- **Domain & Tags:** Storage | `pv`, `pvc`, `hostPath`, `nodeAffinity`, `retain`, `reclaim-policy`
- **Task Requirements:**
  - Create namespace `exercise-12`.
  - PV `my-pv`: `1Gi`, `ReadWriteOnce`, `storageClassName: manual`, `Retain`, `hostPath: /data/exercise-12` (`DirectoryOrCreate`), `nodeAffinity` matching storage node hostname.
  - PVC `my-pvc` in `exercise-12`: `500Mi`, `ReadWriteOnce`, `manual`.
  - Pod `storage-consumer` mounting `my-pvc` at `/data`; write `/data/test.txt`, recreate Pod to prove persistence; delete PVC and confirm PV becomes `Released`. Also covers recovering a `Released` PV (`claimRef: null` + `volumeName`).
- **Solution Approach:** Apply PV, PVC, Pod YAML; verify with `exec`; patch PV `claimRef: null` for recovery.
- **Verification Idea:** Assert PV `manual`/`Retain`/`1Gi`, PVC `Bound`, Pod `Running` on matching node, persisted file readable after Pod recreation, and PV status `Released` after PVC deletion.
- **Compatibility:** **`CKX-COMPATIBLE`** *(cleanup mentions `docker exec` or `ssh` only to remove hostPath marker file)*

### Ex 13 — Helm Install, Upgrade, and Rollback
- **Source:** `exercises/13-helm-install-upgrade/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `helm`, `install`, `upgrade`, `rollback`
- **Task Requirements:**
  - Add Bitnami repo (`https://charts.bitnami.com/bitnami`) and update.
  - Install release `web` (`bitnami/nginx`) in `exercise-13` with `--create-namespace --set replicaCount=2`.
  - Upgrade to `replicaCount=3`, check history (2 revisions), rollback to revision 1.
- **Solution Approach:** `helm repo add/update`, `helm install`, `helm upgrade`, `helm history`, `helm rollback web 1 -n exercise-13`.
- **Verification Idea:** `helm list -n exercise-13` shows `web` deployed; `helm history` has 3 revisions; Deployment `spec.replicas == 2`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires internet/chart access)*

### Ex 14 — Kustomize: Base and Overlay
- **Source:** `exercises/14-kustomize-overlays/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `kustomize`, `overlay`, `apply-k`
- **Task Requirements:**
  - Create `kustomize-lab/base/` with Deployment `app` (`nginx:1.27`, 1 replica), ClusterIP Service `app-svc` (port 80), and `kustomization.yaml`.
  - Create `kustomize-lab/overlays/staging/kustomization.yaml` setting `namespace: exercise-14`, `commonLabels: {env: staging}`, and `replicas: [{name: app, count: 3}]`.
  - Create ns `exercise-14` and apply with `kubectl apply -k`.
- **Solution Approach:** Relative path `resources: [../../base]` in overlay; preview with `kubectl kustomize`, apply with `kubectl apply -k kustomize-lab/overlays/staging/`.
- **Verification Idea:** Deployment `app` in `exercise-14` has 3 ready replicas and label `env=staging`; Service `app-svc` exists on port 80.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 15 — Gateway API: Gateway and HTTPRoute
- **Source:** `exercises/15-gateway-api/README.md`
- **Domain & Tags:** Services & Networking | `gateway-api`, `gateway`, `httproute`, `gatewayclass`
- **Task Requirements:**
  - Create ns `exercise-15` and discover existing `GatewayClass`.
  - Create Gateway `web-gateway` (HTTP listener port 80, `allowedRoutes.namespaces.from: Same`).
  - Create Deployment `web` (`nginx:1.28`, 2 replicas) and ClusterIP Service `web-svc` (port 80).
  - Create HTTPRoute `web-route` referencing `web-gateway`, matching `PathPrefix /` -> `web-svc:80`.
- **Solution Approach:** Apply `gateway.networking.k8s.io/v1` Gateway and HTTPRoute manifests.
- **Verification Idea:** Check Gateway condition `Programmed: True`, HTTPRoute `status.parents[].conditions` `Accepted: True`, backend pods ready.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires GatewayClass controller installed)*

### Ex 16 — Horizontal Pod Autoscaler
- **Source:** `exercises/16-hpa/README.md`
- **Domain & Tags:** Workloads & Scheduling | `hpa`, `autoscaling`, `metrics-server`, `resources`
- **Task Requirements:**
  - Create ns `exercise-16`, verify `metrics-server`.
  - Create Deployment `load-app` (`nginx:1.27` or `hpa-example`, 1 replica, CPU request `50m`, limit `100m`) and Service `load-svc` (port 80).
  - Create HPA targeting `load-app`: min 1, max 5, `type: Utilization`, `averageUtilization: 50`.
  - Generate load and observe scaling.
- **Solution Approach:** Apply Deployment with CPU requests, expose Service, `kubectl autoscale deployment load-app -n exercise-16 --cpu-percent=50 --min=1 --max=5` (or `autoscaling/v2` YAML).
- **Verification Idea:** Verify HPA `spec.minReplicas==1`, `maxReplicas==5`, `metrics[0].resource.target.type=="Utilization"`, `averageUtilization==50`, and non-`<unknown>` status target.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires `metrics-server`)*

### Ex 17 — kubectl debug: Pod and Node
- **Source:** `exercises/17-kubectl-debug/README.md`
- **Domain & Tags:** Troubleshooting | `kubectl-debug`, `ephemeral-container`, `node-debug`
- **Task Requirements:**
  - Part A: Create ns `exercise-17`, Pod `broken-app` (`nginx:1.27`), attach ephemeral debug container `busybox:1.36` with `--target=broken-app`, verify nginx process & network.
  - Part B: Run `kubectl debug node/<node-name> -it --image=busybox:1.36`, `chroot /host`, check `systemctl status kubelet` / `journalctl` / `crictl ps`.
- **Solution Approach:** `kubectl debug broken-app -n exercise-17 -it --image=busybox:1.36 --target=broken-app`; `kubectl debug node/<node> -it --image=busybox:1.36` then `chroot /host`.
- **Verification Idea:** Check `status.ephemeralContainerStatuses` on `broken-app` has `targetContainerName: broken-app`; confirm node debug pod mounts host root.
- **Compatibility:** **`CKX-COMPATIBLE`** *(runs via `kubectl debug` API without SSH; Part B needs privileged pod permissions)*

### Ex 18 — CRI-dockerd Installation & Configuration (Supplemental)
- **Source:** `exercises/18-cri-dockerd-setup/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration (Supplemental) | `cri-dockerd`, `docker`, `container-runtime`, `systemd`, `sysctl`
- **Task Requirements:**
  - Load `overlay` and `br_netfilter` kernel modules; configure sysctl (`bridge-nf-call-iptables`, `ip_forward`, `ipv6.conf.all.forwarding`).
  - Install Docker (`docker.io`), download `cri-dockerd` release tarball, install binary to `/usr/local/bin/`.
  - Create & enable `cri-docker.service` and `cri-docker.socket`, verify `/run/cri-dockerd.sock` and `crictl version`.
- **Solution Approach:** Node-level `modprobe`, `sysctl --system`, `apt-get`, `wget`/`tar`, systemd unit files, `systemctl enable --now`.
- **Verification Idea:** Host-level checks (`lsmod`, `sysctl`, `systemctl status cri-docker`, `ls -la /run/cri-dockerd.sock`, `crictl version`).
- **Compatibility:** **`NODE-SSH-ONLY`**

### Ex 19 — Classic Ingress
- **Source:** `exercises/19-ingress-classic/README.md`
- **Domain & Tags:** Services & Networking | `ingress`, `path-routing`, `ingressclass`
- **Task Requirements:**
  - Namespace `exercise-19`.
  - Deployments `web-app` (`nginx:1.28`, 2 replicas) + Service `web-service:80`; `api-app` (`nginx:1.28`, 2 replicas) + Service `api-service:8080`.
  - Ingress `app-ingress` (`ingressClassName: nginx`): `/` (`Prefix`) -> `web-service:80`, `/api` (`Prefix`) -> `api-service:8080`, `defaultBackend` -> `web-service:80`.
- **Solution Approach:** Create deployments & ClusterIP services, verify endpoints, apply `networking.k8s.io/v1` Ingress YAML.
- **Verification Idea:** Check `ingress/app-ingress` class, `defaultBackend`, both `Prefix` path rules, and backing services/endpoints.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires Ingress controller for `ADDRESS` & live HTTP routing)*

### Ex 20 — Pod Security Standards
- **Source:** `exercises/20-pod-security-standards/README.md`
- **Domain & Tags:** Workloads & Scheduling | `pss`, `psa`, `securityContext`, `restricted`, `baseline`, `audit`
- **Task Requirements:**
  - Namespace `exercise-20`: label `pod-security.kubernetes.io/enforce=restricted`; verify privileged pod rejected; deploy compliant `secure-pod` (`runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `drop: [ALL]`).
  - Namespace `exercise-20-baseline`: `enforce=baseline`; allow non-privileged, reject privileged.
  - Namespace `exercise-20-audit`: `audit=restricted` (and optional `warn=restricted`, note typo in source verify snippet that also sets `enforce=restricted`); verify violating pod runs with audit annotations.
- **Solution Approach:** `kubectl label ns` with full `pod-security.kubernetes.io/<mode>=<level>` keys; test with `--dry-run=server` and compliant Pod YAML.
- **Verification Idea:** Inspect namespace labels and run `--dry-run=server` probes for privileged/non-compliant pods (rejected in `enforce`, allowed in `audit`).
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 21 — Jobs and CronJobs
- **Source:** `exercises/21-jobs-cronjobs/README.md`
- **Domain & Tags:** Workloads & Scheduling | `job`, `cronjob`, `batch`, `completions`, `parallelism`
- **Task Requirements:**
  - Job `cleanup-job` (`busybox:1.37`, `echo "Cleanup complete"`, `completions: 3`, `parallelism: 1`, `backoffLimit: 3`).
  - CronJob `hourly-backup` (`0 * * * *`, `busybox:1.37`, `successfulJobsHistoryLimit: 3`).
  - Manually trigger a Job from `hourly-backup` and verify logs.
- **Solution Approach:** Apply `batch/v1` Job and CronJob manifests; trigger manually with `kubectl create job hourly-backup-manual-1 --from=cronjob/hourly-backup`.
- **Verification Idea:** Check `job/cleanup-job` `status.succeeded == 3`, `cronjob/hourly-backup` schedule/history limit, and manual job `Complete` with logs.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 22 — PriorityClass
- **Source:** `exercises/22-priorityclass/README.md`
- **Domain & Tags:** Workloads & Scheduling | `priorityclass`, `preemption`, `scheduling`
- **Task Requirements:**
  - PriorityClass `high-priority` (`value: 1000`, `preemptionPolicy: PreemptLowerPriority`).
  - PriorityClass `low-priority` (`value: 10`, `preemptionPolicy: Never`).
  - Pod `critical-app` (`nginx:1.28`) using `high-priority`; Pod `background-job` (`busybox:1.37`, `sleep 3600`) using `low-priority`.
- **Solution Approach:** Apply `scheduling.k8s.io/v1` PriorityClasses and Pods with `spec.priorityClassName`.
- **Verification Idea:** Assert PriorityClass values/policies and `spec.priority` on both Pods (`1000` and `10`).
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 23 — Resource Requests Tuning
- **Source:** `exercises/23-resource-requests-tuning/README.md`
- **Domain & Tags:** Workloads & Scheduling | `resources`, `requests`, `pending`, `scheduling`
- **Task Requirements:**
  - Namespace `exercise-23`.
  - Create Deployment `web` (`nginx:1.27`, 3 replicas) with too-high requests (`512Mi` mem, `500m` CPU) causing `Pending` pods.
  - Inspect node allocatable vs allocated resources, calculate suitable requests, update Deployment (e.g., `128Mi` mem, `100m` CPU) so all 3 replicas schedule and run.
- **Solution Approach:** `kubectl describe pod` / `kubectl describe node`, reduce `resources.requests` in Deployment manifest, apply.
- **Verification Idea:** Confirm `deploy/web` has `readyReplicas == 3` and requests fit within node allocatable capacity.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 24 — PriorityClass and Patch Operations
- **Source:** `exercises/24-priorityclass-patch/README.md`
- **Domain & Tags:** Workloads & Scheduling | `priorityclass`, `kubectl-patch`, `deployment`
- **Task Requirements:**
  - Namespace `exercise-24`.
  - Create PriorityClass `high-priority` with `value: 999999999`, description `"Critical workload"`.
  - Create Deployment `critical-app` (`busybox:1.36`, 1 replica) without `priorityClassName`.
  - Use `kubectl patch` to set `spec.template.spec.priorityClassName: high-priority`.
- **Solution Approach:** `kubectl create priorityclass`, `kubectl create deployment`, `kubectl patch deployment critical-app -p '{"spec":{"template":{"spec":{"priorityClassName":"high-priority"}}}}'`.
- **Verification Idea:** Check PriorityClass value `999999999`, Deployment template `priorityClassName`, and Pod `spec.priorityClassName == high-priority`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 25 — Storage with WaitForFirstConsumer Binding
- **Source:** `exercises/25-storage-waitforfirstconsumer/README.md`
- **Domain & Tags:** Storage | `storageclass`, `WaitForFirstConsumer`, `local-pv`, `pvc`
- **Task Requirements:**
  - Namespace `exercise-25`.
  - StorageClass `local-storage`: `provisioner: kubernetes.io/no-provisioner`, `volumeBindingMode: WaitForFirstConsumer`.
  - Local PV `local-pv-1`: `1Gi`, `ReadWriteOnce`, `local-storage`, `local.path: /tmp/k8s-pv`, `nodeAffinity` to target node.
  - PVC `local-pvc`: `1Gi`, `local-storage` (observe `Pending` before consumer Pod).
  - Pod `app-pod` (`busybox:1.36`, mounts `local-pvc` at `/data`) -> observe transition to `Bound` and test write/read.
- **Solution Approach:** Apply SC, PV, PVC, verify `Pending`, apply Pod, verify `Bound` and write `/data/test.txt`.
- **Verification Idea:** Assert SC `volumeBindingMode == WaitForFirstConsumer`, PVC `Bound` after Pod creation, Pod `Running` on matching node, and file readable in `/data/test.txt`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 26 — CRI-dockerd Installation and Configuration (Supplemental)
- **Source:** `exercises/26-cri-dockerd-setup/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration (Supplemental) | `cri-dockerd`, `deb`, `kubelet`, `systemd`
- **Task Requirements:**
  - SSH to worker node, install `cri-dockerd` `.deb` package (`v0.3.14`).
  - Load `overlay` & `br_netfilter`, enable `net.ipv4.ip_forward=1`.
  - Enable & start `cri-dockerd`, verify `/run/cri-dockerd.sock`.
  - Configure kubelet with `--container-runtime-endpoint=unix:///run/cri-dockerd.sock`, restart kubelet, verify node Ready.
- **Solution Approach:** Node-level `dpkg -i`, `modprobe`, `sysctl`, `systemctl`, edit kubelet config, `daemon-reload` + restart `kubelet`.
- **Verification Idea:** Host checks (`ls -la /run/cri-dockerd.sock`, `systemctl status cri-dockerd`, `lsmod`, `cat /proc/sys/net/ipv4/ip_forward`, `kubectl get nodes`).
- **Compatibility:** **`NODE-SSH-ONLY`**

### Ex 27 — CNI Installation (Calico/Tigera Operator)
- **Source:** `exercises/27-cni-tigera-install/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `cni`, `calico`, `tigera`, `pod-network-cidr`
- **Task Requirements:**
  - Verify cluster pod CIDR from `kubeadm-config` ConfigMap / `kube-controller-manager`.
  - Apply `tigera-operator.yaml` (`v3.28.0`), wait for `deployment/tigera-operator` in `tigera-operator`.
  - Create `Installation` CR (`operator.tigera.io/v1`, name `default`) with matching `cidr` and `VXLANCrossSubnet`. *(Note: drop stray `pointerSize: Felix` line from source snippet.)*
  - Wait for `calico-system` pods, verify pod-to-pod connectivity and NetworkPolicy enforcement.
- **Solution Approach:** `kubectl describe cm kubeadm-config -n kube-system`, `kubectl apply -f tigera-operator.yaml`, apply `Installation` CR.
- **Verification Idea:** Check `tigera-operator` available, `calico-system` pods Ready, cross-pod ping succeeds, NetworkPolicy blocks unauthorized traffic.
- **Compatibility:** **`CKX-COMPATIBLE`** *(pure `kubectl` manifests; requires cluster without conflicting pre-installed CNI)*

### Ex 28 — Complex NetworkPolicy (Multi-Namespace, Traffic Control)
- **Source:** `exercises/28-network-policy-complex/README.md` (+ `setup.sh`, `verify.sh`, `reset.sh`)
- **Domain & Tags:** Services & Networking | `networkpolicy`, `multi-namespace`, `default-deny`, `ingress`, `egress`, `dns`
- **Task Requirements:**
  - Seeded namespaces: `ex28-frontend`, `ex28-backend`, `ex28-database` (`frontend-web`, `backend-api:8080/8081`, `database-redis:6379`).
  - Default-deny Ingress & Egress in all 3 namespaces.
  - Allow DNS egress (UDP/TCP 53) to `kube-system` + `k8s-app: kube-dns` in all 3.
  - Allow `frontend` -> `backend:8080` (egress + ingress) and `backend` -> `database:6379` (egress + ingress).
  - Deny `frontend` -> `backend:8081`, `frontend` -> `database:6379`, `backend` -> `frontend:8080`.
- **Solution Approach:** Apply 10 `NetworkPolicy` objects (3 default-deny, 3 allow-dns, 4 paired ingress/egress rules with combined `namespaceSelector` + `podSelector`).
- **Verification Idea:** Reuse `verify.sh` logic — 6/6 matrix connectivity checks (3 allowed, 3 denied + DNS from all 3 namespaces).
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires NetworkPolicy-enforcing CNI)*

### Ex 29 — Troubleshoot Broken Cluster (Incorrect etcd Endpoint)
- **Source:** `exercises/29-troubleshoot-etcd-endpoint/README.md`
- **Domain & Tags:** Troubleshooting | `etcd`, `kube-apiserver`, `static-pod`, `control-plane`
- **Task Requirements:**
  - API server fails to start due to wrong `--etcd-servers=` IP/port (e.g., `2384` or wrong host).
  - SSH to control-plane node, inspect `/etc/kubernetes/manifests/etcd.yaml` (`--listen-client-urls`), fix `--etcd-servers=` in `/etc/kubernetes/manifests/kube-apiserver.yaml`.
  - Wait for kubelet to restart static pod and verify cluster health.
- **Solution Approach:** `grep "listen-client-urls" /etc/kubernetes/manifests/etcd.yaml`, update `--etcd-servers=` in `kube-apiserver.yaml`, optionally restart kubelet if needed.
- **Verification Idea:** `kube-apiserver-<node>` Running, `kubectl get nodes` and `kubectl get pods -A` succeed.
- **Compatibility:** **`NODE-SSH-ONLY`**

### Ex 30 — TLS Configuration Update (Cipher Support, Supplemental)
- **Source:** `exercises/30-tls-configuration-update/README.md`
- **Domain & Tags:** Supplemental (Application TLS / Workloads) | `tls`, `configmap`, `rollout-restart`, `openssl`
- **Task Requirements:**
  - Service currently supports only TLS 1.3 via ConfigMap.
  - Update ConfigMap to *add* TLS 1.2 support while keeping TLS 1.3 enabled.
  - Restart Deployment (`kubectl rollout restart`) and verify both TLS 1.2 and TLS 1.3 handshakes work.
- **Solution Approach:** `kubectl edit cm <name>`, `kubectl rollout restart deployment/<name>`, verify with `echo | openssl s_client -connect <ip>:<port> -tls1_2` and `-tls1_3`.
- **Verification Idea:** Inspect ConfigMap keys/values, confirm rollout completed (new Pod UID/timestamp), test both TLS 1.2 and TLS 1.3 connections via `port-forward` or pod exec.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 31 — Argo CD Setup (GitOps Deployment, Supplemental)
- **Source:** `exercises/31-argocd-gitops-setup/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration (Supplemental) | `argocd`, `gitops`, `crd`, `application`
- **Task Requirements:**
  - Create namespace `argocd`, install Argo CD (`v2.10.3/manifests/install.yaml`), wait for `deployment/argocd-server`.
  - Create `Application` CR (`argoproj.io/v1alpha1`) `my-app` in `argocd` pointing to `https://github.com/argoproj/argocd-example-apps.git` path `guestbook` -> `default` namespace with automated sync (`prune`, `selfHeal`, `CreateNamespace=true`).
- **Solution Approach:** `kubectl create ns argocd`, `kubectl apply -n argocd -f .../install.yaml`, apply `Application` YAML.
- **Verification Idea:** `deployment/argocd-server` available, `kubectl get application my-app -n argocd -o jsonpath='{.status.sync.status}'` == `Synced`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires internet access for manifests & Git repo)*

### Ex 32 — Troubleshoot a Service with No Endpoints
- **Source:** `exercises/32-service-endpoints-troubleshooting/README.md`
- **Domain & Tags:** Services & Networking | `service`, `endpoints`, `endpointslice`, `selector`, `dns`
- **Task Requirements:**
  - Seeded ns `exercise-32`: Deployment `payments` (`nginx:1.28`, 2 replicas, label `app=payments`), Service `payments` (selector broken to `app=payment`, port 80), test Pod `netcheck` (`busybox:1.36`).
  - Fix Service selector without modifying Deployment; confirm EndpointSlice has 2 ready IPs; test DNS & HTTP from `netcheck`.
- **Solution Approach:** `kubectl patch service payments -n exercise-32 --type=merge -p '{"spec":{"selector":{"app":"payments"}}}'`.
- **Verification Idea:** EndpointSlice for `payments` has 2 ready addresses; `nslookup payments.exercise-32.svc.cluster.local` & `wget` from `netcheck` succeed.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 33 — Named Container Ports and NodePort
- **Source:** `exercises/33-named-port-nodeport/README.md`
- **Domain & Tags:** Services & Networking | `named-port`, `nodeport`, `service`, `deployment`
- **Task Requirements:**
  - Seeded ns `exercise-33`: Deployment `catalog` (`nginx:1.28`, 2 replicas, no container port declared).
  - Patch Pod template to add named container port `web` (`containerPort: 80`, `TCP`).
  - Create NodePort Service `catalog-svc`: `port: 80`, `targetPort: web`, `nodePort: 30080`.
- **Solution Approach:** Strategic patch on `deployment/catalog`; apply `Service` YAML referencing `targetPort: web`.
- **Verification Idea:** Check container port name `web:80`, Service `type==NodePort`/`nodePort==30080`/`targetPort=="web"`, EndpointSlice has 2 ready IPs, HTTP check to `catalog-svc:80` succeeds.
- **Compatibility:** **`CKX-COMPATIBLE`**

### Ex 34 — CRD Discovery and kubectl explain
- **Source:** `exercises/34-crd-discovery/README.md`
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `crd`, `custom-resource`, `kubectl-explain`, `api-resources`
- **Task Requirements:**
  - Seeded CRD `databases.platform.example` (group `platform.example`, version `v1`, scope `Namespaced`, shortName `db`, spec fields `engine`, `replicas`, `storage`) and ns `exercise-34`.
  - Discover group/scope/served version/shortName; inspect via `api-resources` and `kubectl explain`.
  - Create `Database` CR `main-db` in `exercise-34` (`engine: postgres`, `replicas: 2`, `storage: 10Gi`), verify, and delete.
- **Solution Approach:** `kubectl get crd`, `kubectl api-resources --api-group=platform.example`, `kubectl explain database.spec.engine --api-version=platform.example/v1`, apply/get/delete CR YAML.
- **Verification Idea:** Check CRD discovery output and validate CR fields on creation (note: delete step is transient; for auto-grading either check before delete or keep CR).
- **Compatibility:** **`CKX-COMPATIBLE`**

---

## Part 2: Mock Exam 01 (`mock-exams/MOCK-EXAM-01.md`)

> Kind lab coverage from `mock-exams/mock-1/lab/README.md`: seeds and auto-grades **Q1, Q2, Q3, Q5, Q9, Q10, Q11, Q12, Q15**.

### M1-Q01 — Fix a CrashLoopBackOff Deployment
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 1 in `MOCK-EXAM-01-SOLUTIONS.md`)
- **Domain & Tags:** Troubleshooting | `crashloopbackoff`, `configmap`, `volumeMount`, `deployment`
- **Task Requirements:** Deployment `payments-api` in `prod` crashes because `/etc/app/app.env` is missing; must contain `DB_HOST=postgres.prod.svc.cluster.local` and reach Ready.
- **Solution Approach:** `kubectl create configmap payments-api-config --from-literal=app.env='DB_HOST=postgres.prod.svc.cluster.local' -n prod`; mount volume at `/etc/app` in Deployment.
- **Verification Idea:** `rollout status` succeeds, Pods Ready, `kubectl exec deploy/payments-api -n prod -- cat /etc/app/app.env` contains expected string.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M1-Q02 — Service Selector Mismatch
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 2)
- **Domain & Tags:** Services & Networking | `service`, `selector`, `endpoints`
- **Task Requirements:** Service `web` in `dev` has no endpoints despite Running Pods; inspect labels, fix selector, verify traffic.
- **Solution Approach:** Compare `svc/web` selector vs pod labels; `kubectl patch service web -n dev --type=merge -p '{"spec":{"selector":{"app":"web"}}}'` (using actual pod labels).
- **Verification Idea:** Endpoints/EndpointSlices populated; busybox `wget http://web:<port>/` succeeds.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M1-Q03 — Namespace-Scoped RBAC
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 3)
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `rbac`, `role`, `rolebinding`
- **Task Requirements:** Create Role `staging-reader` allowing `list` on `pods` and `deployments` in `staging`; bind to user `dev-user`.
- **Solution Approach:** `kubectl create role staging-reader --verb=list --resource=pods,deployments.apps -n staging`; `kubectl create rolebinding staging-reader-binding --role=staging-reader --user=dev-user -n staging`.
- **Verification Idea:** `kubectl auth can-i list pods -n staging --as=dev-user` (`yes`), `list deployments.apps` (`yes`), `list pods -n default` (`no`).
- **Compatibility:** **`CKX-COMPATIBLE`**

### M1-Q04 — Prepare a Node for Maintenance
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 4)
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `cordon`, `drain`, `pod-selector`, `local-storage`
- **Task Requirements:** Mark `worker-2` unschedulable, evict non-critical workloads while keeping critical local-storage DB pod (`app=database`) running, and explain why node cannot safely be powered off yet.
- **Solution Approach:** `kubectl cordon worker-2`; `kubectl drain worker-2 --ignore-daemonsets --pod-selector='app!=database'`.
- **Verification Idea:** `worker-2` has `spec.unschedulable: true`, non-DB pods evacuated, DB pod still Running on `worker-2`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(multi-node KIND/k3d; text explanation is manual)*

### M1-Q05 — Persistent Storage with a StorageClass
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 5)
- **Domain & Tags:** Storage | `storageclass`, `pvc`, `rwx`, `deployment`
- **Task Requirements:** Namespace `data`; inspect `fast-rwx` StorageClass; create `5Gi` `ReadWriteMany` PVC using `fast-rwx`; mount in Deployment `db-app` at `/data`.
- **Solution Approach:** Apply PVC (`db-storage`, `5Gi`, `ReadWriteMany`, `storageClassName: fast-rwx`); update `deploy/db-app` to mount at `/data`.
- **Verification Idea:** PVC `Bound` with `5Gi` & `ReadWriteMany`, `deploy/db-app` rolled out and Ready with `/data` mounted.
- **Compatibility:** **`CKX-COMPATIBLE`** *(note: true RWX requires RWX StorageClass; mock-1 lab adapts with static hostPath)*

### M1-Q06 — Restrict Network Traffic in a Namespace
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 6 — *note: source solution YAML has mismatched ports/labels vs prompt!*)
- **Domain & Tags:** Services & Networking | `networkpolicy`, `default-deny`, `ingress`
- **Task Requirements:** In ns `shop`: `app=frontend` accepts TCP `80` from Pods in `shop`; `app=backend` accepts TCP `8080` only from `app=frontend`; `app=database` accepts TCP `5432` only from `app=backend`; deny all other ingress.
- **Solution Approach:** Apply default-deny ingress (`podSelector: {}`, `policyTypes: [Ingress]`) plus 3 tier policies matching exact prompt labels/ports (do NOT copy buggy Solution 6 YAML verbatim).
- **Verification Idea:** Check live connectivity matrix across frontend/backend/database/other pods.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires NetworkPolicy-enforcing CNI)*

### M1-Q07 — Horizontal Pod Autoscaler
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 7)
- **Domain & Tags:** Workloads & Scheduling | `hpa`, `autoscaling`
- **Task Requirements:** Create HPA for Deployment `web-app` in `prod`: min `2`, max `8`, target average CPU utilization `60%`.
- **Solution Approach:** Apply `autoscaling/v2` HPA (`web-app-hpa`) targeting `Deployment/web-app` with `type: Utilization`, `averageUtilization: 60`.
- **Verification Idea:** Assert `minReplicas==2`, `maxReplicas==8`, `averageUtilization==60`, `scaleTargetRef.name=="web-app"`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires `metrics-server` for live scaling)*

### M1-Q08 — Ingress with TLS and Host Routing
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 8)
- **Domain & Tags:** Services & Networking | `ingress`, `tls`, `host-routing`
- **Task Requirements:** In ns `apps`, create Ingress for host `api.example.com`, TLS secret `api-tls-cert`, routing `/api` (`Prefix`) and `/health` (`Exact`) to `api-server:80`.
- **Solution Approach:** Apply `networking.k8s.io/v1` Ingress manifest with `tls` block and both path rules.
- **Verification Idea:** Assert host, TLS secretName, and both backend path rules exist on the Ingress object.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires Ingress controller for live TLS termination)*

### M1-Q09 — StatefulSet with Stable Identity
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 9)
- **Domain & Tags:** Workloads & Scheduling | `statefulset`, `headless-service`, `pvc`, `dns`
- **Task Requirements:** Namespace `db`; headless Service `redis-cluster`; StatefulSet `redis-cluster` (3 replicas, `redis:7`, port `6379`), each with `10Gi` PVC (`data`) mounted at `/data`.
- **Solution Approach:** Apply headless Service (`clusterIP: None`) + StatefulSet with `serviceName: redis-cluster` and `volumeClaimTemplates`.
- **Verification Idea:** 3 pods Ready, 3 unique `10Gi` PVCs Bound, DNS resolves `redis-cluster-0.redis-cluster.db.svc.cluster.local`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires dynamic StorageClass or 3 static `10Gi` PVs)*

### M1-Q10 — Resource Quotas and Admission Control
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 10)
- **Domain & Tags:** Workloads & Scheduling | `resourcequota`, `limitrange`, `admission`
- **Task Requirements:** In ns `team-a`: ResourceQuota limiting `requests.cpu: 4`, `requests.memory: 8Gi`; LimitRange requiring container min `100m` CPU / `128Mi` mem; verify Pod requesting `5` CPU / `9Gi` mem is rejected.
- **Solution Approach:** Apply `ResourceQuota` + `LimitRange`; test rejection via `kubectl apply --dry-run=server`.
- **Verification Idea:** Assert quota/limitrange specs and confirm `--dry-run=server` rejects oversized Pod with quota error.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M1-Q11 — Pod Security Admission
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 11)
- **Domain & Tags:** Workloads & Scheduling | `psa`, `pss`, `restricted`, `audit`
- **Task Requirements:** Namespace `restricted`: label `pod-security.kubernetes.io/enforce=restricted` and `pod-security.kubernetes.io/audit=baseline`; confirm privileged Pod rejected.
- **Solution Approach:** `kubectl label ns restricted pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/audit=baseline --overwrite`.
- **Verification Idea:** Assert namespace labels and `--dry-run=server` rejects a `privileged: true` Pod.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M1-Q12 — CronJob Scheduling and Retry Behavior
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 12)
- **Domain & Tags:** Workloads & Scheduling | `cronjob`, `job`, `backoffLimit`, `concurrencyPolicy`
- **Task Requirements:** CronJob `db-cleanup` in `ops`: schedule `*/5 * * * *`, `busybox`, command `sh -c 'echo cleanup; date'`, `backoffLimit: 2`, `concurrencyPolicy: Forbid`. Trigger manually once and verify completion.
- **Solution Approach:** Apply CronJob YAML (`backoffLimit` inside `jobTemplate.spec`); `kubectl create job db-cleanup-manual --from=cronjob/db-cleanup -n ops`.
- **Verification Idea:** Assert CronJob fields and manual Job `condition=Complete`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M1-Q13 — Diagnose a Node That Is Not Ready
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 13)
- **Domain & Tags:** Troubleshooting | `node`, `notready`, `kubelet`, `systemd`
- **Task Requirements:** Worker node is `NotReady` because `kubelet` is stopped; diagnose via node conditions & `journalctl -u kubelet`, restart `kubelet`, verify `Ready`.
- **Solution Approach:** SSH to worker, `sudo systemctl status kubelet`, `sudo journalctl -u kubelet -n 100 --no-pager`, `sudo systemctl start kubelet`.
- **Verification Idea:** `kubectl wait --for=condition=Ready node/<node-name>`.
- **Compatibility:** **`NODE-SSH-ONLY`**

### M1-Q14 — API Server Audit Log Review
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 14)
- **Domain & Tags:** Troubleshooting | `audit-logs`, `kube-apiserver`, `configmap`, `jq`
- **Task Requirements:** Investigate unauthorized access to ConfigMaps in `default` using API server audit config & logs (identify user/SA, ConfigMap name, status, timestamp).
- **Solution Approach:** SSH to control plane, grep `--audit-(policy-file|log-path)` in `/etc/kubernetes/manifests/kube-apiserver.yaml`, filter JSON log with `jq`.
- **Verification Idea:** Manual/answer-key check against seeded audit log record.
- **Compatibility:** **`NODE-SSH-ONLY`**

### M1-Q15 — Job Completion and Failure Handling
- **Source:** `mock-exams/MOCK-EXAM-01.md` (Solution 15)
- **Domain & Tags:** Workloads & Scheduling | `job`, `completions`, `parallelism`, `restartPolicy`
- **Task Requirements:** In ns `batch`, create Job (`date-report`) with `busybox`, prints date after short delay, `restartPolicy: Never`, `completions: 3`, `parallelism: 1`.
- **Solution Approach:** Apply `batch/v1` Job manifest and wait for completion.
- **Verification Idea:** Assert `spec.completions==3`, `spec.parallelism==1`, `restartPolicy=="Never"`, `status.succeeded==3`.
- **Compatibility:** **`CKX-COMPATIBLE`**

---

## Part 3: Mock Exam 02 (`mock-exams/MOCK-EXAM-02.md`)

> Kind lab coverage from `mock-exams/mock-2/lab/README.md` (2-node KIND config `kind-config.yaml`): auto-grades **Q2, Q3, Q4, Q6, Q7, Q8, Q9, Q11, Q13, Q15** (plus **Q1** & **Q12** are kind-compatible manual checks).

### M2-Q01 — Service Discovery and DNS
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 1 in `MOCK-EXAM-02-SOLUTIONS.md`)
- **Domain & Tags:** Services & Networking | `dns`, `service`, `cross-namespace`, `endpoints`
- **Task Requirements:** From ns `backend`, determine FQDN (`web-ui.frontend.svc.cluster.local`) and short cross-namespace name (`web-ui.frontend`) for `web-ui` Service (TCP `3000`) in `frontend`; test DNS/HTTP and diagnose if endpoints missing.
- **Solution Approach:** `kubectl run` busybox in `backend` for `nslookup` and `wget`; inspect `svc/web-ui` endpoints/selector and pod labels.
- **Verification Idea:** Diagnostic (no mutation); verify DNS resolves and identify selector mismatch.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q02 — Deployment Rollback
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 2)
- **Domain & Tags:** Workloads & Scheduling | `deployment`, `rollback`, `rollout-history`
- **Task Requirements:** Deployment `payment-service` in `prod` has a faulty image; inspect history, roll back to previous revision, verify rollout & image.
- **Solution Approach:** `kubectl rollout history deployment/payment-service -n prod`; `kubectl rollout undo deployment/payment-service -n prod`.
- **Verification Idea:** Assert image reverted to known-good tag (e.g., `nginx:1.28`), rollout Ready, revisions retained.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q03 — Secret as Environment Variables
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 3)
- **Domain & Tags:** Workloads & Scheduling | `secret`, `env`, `secretKeyRef`, `deployment`
- **Task Requirements:** In ns `apps`, create Secret `db-creds` (`username=dbuser`, `password=secret123`, `database=appdb`). Inject into `app-deploy` as `DB_USERNAME`, `DB_PASSWORD`, `DB_DATABASE` via `secretKeyRef`; verify without printing values.
- **Solution Approach:** `kubectl create secret generic db-creds -n apps --from-literal=...`; patch/edit `deploy/app-deploy` `env[].valueFrom.secretKeyRef`.
- **Verification Idea:** Check Secret keys, Deployment `secretKeyRef` refs, and `kubectl exec` `test -n "$DB_USERNAME" && test -n "$DB_PASSWORD" && test -n "$DB_DATABASE"`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q04 — DaemonSet Tolerations
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 4)
- **Domain & Tags:** Workloads & Scheduling | `daemonset`, `tolerations`, `taints`, `control-plane`
- **Task Requirements:** Add toleration for `node-role.kubernetes.io/control-plane:NoSchedule` to DaemonSet `monitoring-agent` in `monitoring` without changing its image.
- **Solution Approach:** Edit/patch `ds/monitoring-agent` `spec.template.spec.tolerations` with `key: node-role.kubernetes.io/control-plane`, `operator: Exists`, `effect: NoSchedule`.
- **Verification Idea:** Assert toleration exists, `desiredNumberScheduled == numberReady`, and a Pod runs on the control-plane node.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires multi-node KIND with control-plane taint)*

### M2-Q05 — API Server Troubleshooting
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 5)
- **Domain & Tags:** Troubleshooting | `kube-apiserver`, `etcd`, `kubelet`, `audit-logs`, `read-only`
- **Task Requirements:** Read-only investigation of slow API server: status/logs/`/readyz?verbose`, node & etcd health, kubelet logs, and existing audit logs if configured. Do not modify cluster.
- **Solution Approach:** `kubectl get --raw='/readyz?verbose'`, `kubectl logs -n kube-system <apiserver>`, `sudo journalctl -u kubelet`, optional `jq` on audit log.
- **Verification Idea:** Diagnostic report only (not auto-scored in mock-2 lab).
- **Compatibility:** **`NODE-SSH-ONLY`** *(requires control-plane node access for `journalctl -u kubelet` and optional audit logs)*

### M2-Q06 — Apply a ConfigMap Update
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 6)
- **Domain & Tags:** Workloads & Scheduling | `configmap`, `rollout-restart`, `deployment`
- **Task Requirements:** `catalog-config` mounted in Deployment `catalog` (`apps`) was updated; trigger rolling restart (no third-party reloader) and verify new Pods are Ready with updated file.
- **Solution Approach:** `kubectl rollout restart deployment/catalog -n apps`; `kubectl rollout status deployment/catalog -n apps`.
- **Verification Idea:** Check `kubectl.kubernetes.io/restartedAt` annotation, Ready Pods, and mounted config file content inside container.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q07 — PriorityClass and Scheduling
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 7)
- **Domain & Tags:** Workloads & Scheduling | `priorityclass`, `scheduling`, `preemption`
- **Task Requirements:** Create PriorityClasses `critical-workload` (`1000`) and `standard-workload` (`100`); assign two Pods to critical and one to standard; verify assigned priorities.
- **Solution Approach:** Apply two PriorityClasses and three Pods (`critical-1`, `critical-2`, `standard-1`) with `priorityClassName`.
- **Verification Idea:** Assert PriorityClass values `1000`/`100` and each Pod's `spec.priorityClassName` + `spec.priority`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q08 — Expose a Service with NodePort
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 8)
- **Domain & Tags:** Services & Networking | `service`, `nodeport`, `endpoints`
- **Task Requirements:** In ns `legacy`, expose Pods labeled `app=legacy` (TCP `3000`) via NodePort Service `legacy-app` (`port: 3000`, `targetPort: 3000`, `nodePort: 30080`).
- **Solution Approach:** Apply `v1` Service YAML with `type: NodePort`, `selector: {app: legacy}`, `nodePort: 30080`.
- **Verification Idea:** Assert Service type/ports/nodePort, non-empty endpoints, and internal HTTP check on port `3000`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q09 — CronJob Schedule and Suspension
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 9)
- **Domain & Tags:** Workloads & Scheduling | `cronjob`, `timezone`, `suspend`, `history`
- **Task Requirements:** CronJob `daily-backup` in `ops`: schedule `0 2 * * *`, `timeZone: Etc/UTC`, command `echo backup started`, `successfulJobsHistoryLimit: 3`, initially `suspend: true`, verify, then resume (`suspend: false`).
- **Solution Approach:** Apply CronJob YAML (`suspend: true`), inspect, then `kubectl patch cronjob daily-backup -n ops --type=merge -p '{"spec":{"suspend":false}}'`.
- **Verification Idea:** Assert schedule, `timeZone`, `successfulJobsHistoryLimit==3`, and `suspend==false`.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q10 — Renew kubeadm Certificates
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 10)
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `kubeadm`, `certs`, `renew`, `static-pod`, `control-plane`
- **Task Requirements:** On control-plane node: check cert expiration, renew certs with `kubeadm`, restart static control-plane Pods safely, recheck expiration & API server health.
- **Solution Approach:** `sudo kubeadm certs check-expiration`, `sudo kubeadm certs renew all`, move/restore manifests in `/etc/kubernetes/manifests/`, verify `/readyz?verbose`.
- **Verification Idea:** `kubeadm certs check-expiration` shows extended dates; control-plane pods Running and `/readyz` returns `ok`.
- **Compatibility:** **`NODE-SSH-ONLY`**

### M2-Q11 — Pod Disruption Budget
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 11)
- **Domain & Tags:** Workloads & Scheduling | `pdb`, `eviction`, `drain`, `availability`
- **Task Requirements:** Deployment `web` in `apps` has 10 Ready replicas (`app=web`). Create PodDisruptionBudget `web-pdb` with `minAvailable: 8`, attempt worker drain, explain behavior.
- **Solution Approach:** Apply `policy/v1` PDB (`minAvailable: 8`, `selector.matchLabels.app: web`); test `kubectl drain <worker> --ignore-daemonsets`.
- **Verification Idea:** Assert PDB `minAvailable==8`, selector `app=web`, `currentHealthy==10`, `disruptionsAllowed==2`.
- **Compatibility:** **`CKX-COMPATIBLE`** *(multi-node KIND for drain check)*

### M2-Q12 — Work with a Custom Resource
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 12)
- **Domain & Tags:** Cluster Architecture, Installation & Configuration | `crd`, `custom-resource`, `api-resources`
- **Task Requirements:** Discover served API version of existing CRD `databases.example.com`, apply provided `database-sample.yaml`, verify via API, and delete it (no direct etcd access).
- **Solution Approach:** `kubectl get crd databases.example.com`, `kubectl apply -f database-sample.yaml`, `kubectl get databases.example.com`, `kubectl delete -f database-sample.yaml`.
- **Verification Idea:** Transient create/delete task — verify sample CR exists with valid fields before cleanup step.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q13 — Pod Security Admission
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 13)
- **Domain & Tags:** Workloads & Scheduling | `psa`, `pss`, `restricted`, `warn`, `securityContext`
- **Task Requirements:** Namespace `restricted` labeled `enforce=restricted` and `warn=restricted`; create compliant `restricted-pod` (`runAsNonRoot`, `seccompProfile: RuntimeDefault`, `allowPrivilegeEscalation: false`, `drop: [ALL]`); confirm `blocked-pod` (`privileged: true`) is rejected.
- **Solution Approach:** `kubectl label ns restricted ...`; apply compliant Pod YAML; test rejection with `--dry-run=server`.
- **Verification Idea:** Assert namespace labels, `restricted-pod` Ready, privileged probe rejected by server.
- **Compatibility:** **`CKX-COMPATIBLE`**

### M2-Q14 — Dynamic Volume Provisioning
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 14)
- **Domain & Tags:** Storage | `storageclass`, `pvc`, `dynamic-provisioning`
- **Task Requirements:** Using pre-existing StorageClass `fast-ssd`, create `20Gi` PVC (`fast-ssd-claim`), mount at `/data` in a Pod (`storage-check`), verify bound and mounted.
- **Solution Approach:** Apply PVC (`ReadWriteOnce`, `storageClassName: fast-ssd`, `20Gi`) and Pod manifest.
- **Verification Idea:** Assert PVC `Bound`, Pod `Running`, `df -h /data` succeeds inside Pod.
- **Compatibility:** **`CKX-COMPATIBLE`** *(requires dynamic StorageClass provisioner named `fast-ssd`)*

### M2-Q15 — Namespace Quota and LimitRange
- **Source:** `mock-exams/MOCK-EXAM-02.md` (Solution 15)
- **Domain & Tags:** Workloads & Scheduling | `resourcequota`, `limitrange`, `admission`
- **Task Requirements:** Create ns `batch-jobs` with ResourceQuota (`requests.cpu: 10`, `requests.memory: 20Gi`) and LimitRange (Container min `500m`/`256Mi`, max `4`/`8Gi`). Confirm Pod requesting `5` CPU / `9Gi` mem is rejected by LimitRange.
- **Solution Approach:** Apply `Namespace`, `ResourceQuota`, `LimitRange`; test rejection with oversized Pod `--dry-run=server`.
- **Verification Idea:** Assert quota & limitrange specs and confirm server rejects oversized Pod for exceeding per-container maximum.
- **Compatibility:** **`CKX-COMPATIBLE`**

---

## Part 4: Troubleshooting Playbook (`troubleshooting/README.md`)

16 symptom-based diagnostic scenarios (all tagged under **Troubleshooting** domain).

| # | Scenario Title | Tags | Key Diagnostic / Fix Approach | Verification Check Idea | Compatibility |
|---|---|---|---|---|---|
| 1 | **Pod is Pending** | `pending`, `scheduler`, `taints`, `pvc`, `quota` | `k describe pod` Events; fix requests, nodeSelector, tolerations, PVC binding, or ResourceQuota | Pod transitions to `Running` / `Ready` | **`CKX-COMPATIBLE`** |
| 2 | **Pod is CrashLoopBackOff** | `crashloopbackoff`, `oomkilled`, `exit-codes` | `k logs --previous` & `Last State` exit code (`1`, `127`, `137` OOMKilled, `139`); fix command, env/ConfigMap, or memory limit | Pod `Running` with stable restart count | **`CKX-COMPATIBLE`** |
| 3 | **Pod is ImagePullBackOff** | `imagepullbackoff`, `registry`, `imagePullSecrets` | `k describe pod` Failed events; fix image name/tag or add `imagePullSecrets` | Pod pulls image and reaches `Running` | **`CKX-COMPATIBLE`** |
| 4 | **Node is NotReady** | `node`, `notready`, `kubelet`, `certs`, `swap` | SSH to node: `systemctl status/start kubelet`, `journalctl -u kubelet`, `kubeadm certs renew all`, `swapoff -a` | `k get nodes` shows `Ready` | **`NODE-SSH-ONLY`** |
| 5 | **Service Has No Endpoints** | `service`, `endpoints`, `selector` | `k get endpoints <svc>` vs pod labels; `k patch svc` selector to match | Endpoints/EndpointSlices non-empty | **`CKX-COMPATIBLE`** |
| 6 | **Service Reachable but Wrong Response** | `service`, `targetPort`, `label-collision` | Check `svc` `targetPort` vs container port, check label collisions across deployments, test `localhost:<port>` in pod | HTTP response from Service matches expected backend | **`CKX-COMPATIBLE`** |
| 7 | **DNS Not Resolving** | `dns`, `coredns`, `resolv.conf` | Busybox `nslookup kubernetes.default.svc.cluster.local`; check `kube-dns` pods/endpoints, `coredns` CM, pod `/etc/resolv.conf`; restart CoreDNS | `nslookup` resolves expected ClusterIP | **`CKX-COMPATIBLE`** |
| 8 | **NetworkPolicy Blocking Traffic** | `networkpolicy`, `egress`, `dns`, `labels` | `k describe netpol` & pod labels; add missing UDP/TCP 53 DNS egress or fix `podSelector`/`namespaceSelector` | Allowed connectivity succeeds, disallowed times out | **`CKX-COMPATIBLE`** *(needs enforcing CNI)* |
| 9 | **etcd Issues** | `etcd`, `etcdctl`, `certs`, `restore` | Check `/etc/kubernetes/manifests/etcd.yaml`, `etcdctl endpoint health` with `--cacert`/`--cert`/`--key`, verify `--data-dir` & `hostPath.path` | `etcdctl endpoint health` passes & API responds | **`NODE-SSH-ONLY`** |
| 10 | **Control Plane Down** | `control-plane`, `static-pod`, `crictl` | Inspect `/etc/kubernetes/manifests/`, run `sudo crictl pods` and `sudo crictl logs <id>` when `kubectl` is down | Static pods Running & `k get nodes` succeeds | **`NODE-SSH-ONLY`** |
| 11 | **Helm Release Stuck or Failed** | `helm`, `pending-install`, `rollback` | `helm list -A`, `helm history`, `helm rollback <rel> <rev>` or `helm uninstall --no-hooks` + reinstall | `helm status` shows `deployed` | **`CKX-COMPATIBLE`** |
| 12 | **Gateway API Misconfigured** | `gateway-api`, `httproute`, `parentRefs` | Check `GatewayClass`, Gateway `status.conditions`, HTTPRoute `status.parents`, `parentRefs`, `backendRefs` | Gateway `Programmed: True` & HTTPRoute `Accepted: True` | **`CKX-COMPATIBLE`** *(needs GatewayClass controller)* |
| 13 | **Native Sidecar Not Starting** | `sidecar`, `initContainers`, `restartPolicy` | Ensure `initContainers[].restartPolicy: Always`, shared volume name, inspect `k logs -c <sidecar>` | Pod `READY` count includes sidecar | **`CKX-COMPATIBLE`** |
| 14 | **kubectl debug Not Working** | `kubectl-debug`, `ephemeral-container`, `node-debug` | Pass `--target=<container>` for pod debug; use `chroot /host` for node debug; verify RBAC | Debug container attaches and shares target namespace | **`CKX-COMPATIBLE`** |
| 15 | **CSI Volume Mount Failure** | `csi`, `pvc`, `storageclass`, `FailedMount` | `k describe pod` `FailedMount`, `k describe pvc`, `k get csidrivers`; fix provisioner/SC/accessMode | PVC `Bound` & Pod exits `ContainerCreating` | **`CKX-COMPATIBLE`** |
| 16 | **Kustomize Apply Not Working** | `kustomize`, `overlay`, `apply-k` | Run `k kustomize <dir>/` to inspect rendered YAML; fix relative paths in `kustomization.yaml` | `k apply -k` exits 0 & resources Running | **`CKX-COMPATIBLE`** |
