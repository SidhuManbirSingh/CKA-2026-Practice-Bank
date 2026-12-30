# CKA Node-Admin Drills (`NODE-SSH-ONLY` Guide)

> **Why this guide exists:** CK-X Simulator runs labs inside a managed k3d cluster via `kubectl`/`helm`. It cannot SSH into Linux nodes to run `dpkg`, `systemctl`, `kubeadm`, `etcdutl`, or edit `/etc/kubernetes/manifests/`. Use this exam-focused drill guide on **Killer.sh**, **Killercoda**, or a **local Multipass/Vagrant VM** to practice every `NODE-SSH-ONLY` topic identified across `platformlab`, `sandeep-2026`, and `vj-2025-v2`.

---

## Source Coverage Map

| Drill Topic | Covered In Source Repos |
| --- | --- |
| `cri-dockerd` + `sysctl` networking | `platformlab` Ex 18 & Ex 26 · `sandeep-2026` `cri-docker` · `vj-2025-v2` Q9 |
| `kubeadm` cluster upgrade | `platformlab` Ex 09 |
| `etcd` snapshot backup & offline restore | `platformlab` Troubleshooting #9 · `sandeep-2026` `concepts/etcd` |
| Worker `kubelet` & Node `NotReady` | `platformlab` Ex 11 (A), M1-Q13, Troubleshooting #4 |
| Broken Static Pod manifests (`:2380` → `:2379`) | `platformlab` Ex 10, Ex 29, Troubleshooting #10 · `sandeep-2026` `troubleshooting` · `vj-2025-v2` Q15 |
| `kubeadm certs renew all` | `platformlab` M2-Q10 |
| API Server Audit Logs (`jq`) | `platformlab` Ex 11 (D), M1-Q14, M2-Q05 |

---

## Drill 1: `cri-dockerd` Install, Enable & `sysctl` Parameters

### 1. Load Required Kernel Modules
```bash
sudo tee /etc/modules-load.d/k8s.conf >/dev/null <<'EOF'
overlay
br_netfilter
EOF
sudo modprobe overlay
sudo modprobe br_netfilter
```

### 2. Configure Persistent `sysctl` Networking Parameters
```bash
sudo tee /etc/sysctl.d/k8s.conf >/dev/null <<'EOF'
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
net.ipv6.conf.all.forwarding        = 1
net.netfilter.nf_conntrack_max      = 131072
EOF
sudo sysctl --system
```

### 3. Install & Enable `cri-dockerd` (`.deb` package)
```bash
# Install the provided .deb package (path varies by exam prompt, e.g., /root/cri-dockerd.deb)
sudo dpkg -i /root/cri-dockerd*.deb

# Enable and start the systemd service (and socket if present)
sudo systemctl daemon-reload
sudo systemctl enable --now cri-docker.service cri-docker.socket
```

> **If installing from tarball instead of `.deb`:** Copy binary to `/usr/local/bin/cri-dockerd`, install `cri-docker.service` & `cri-docker.socket` into `/etc/systemd/system/`, then run `systemctl daemon-reload && systemctl enable --now cri-docker.service cri-docker.socket`.

### 4. Verify
```bash
systemctl is-enabled cri-docker.service
systemctl is-active cri-docker.service
ls -la /run/cri-dockerd.sock

for p in \
  net.bridge.bridge-nf-call-iptables \
  net.ipv4.ip_forward \
  net.ipv6.conf.all.forwarding \
  net.netfilter.nf_conntrack_max; do
  echo "$p = $(sysctl -n $p)"
done
```

---

## Drill 2: `kubeadm` Cluster Upgrade

> **Golden Order:** Always upgrade **Control Plane first**, then **one Worker node at a time**. Within each node: **`kubeadm` → `upgrade apply/node` → `kubelet` & `kubectl` → `daemon-reload` + `restart kubelet` → `uncordon`**.

### Step 0: Check Current State & Target Version
```bash
kubectl get nodes -o wide
kubeadm version
# Example target minor repo: v1.35 (replace with the exam's exact target version)
```

### Part A: Control Plane Node
```bash
# 1. Drain control plane node (if workloads run on it)
kubectl drain <control-plane-node> --ignore-daemonsets --delete-emptydir-data

# 2. Bump pkgs.k8s.io apt repository to the target minor version (e.g., v1.35)
TARGET_MINOR="v1.35"
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${TARGET_MINOR}/deb/ /" \
  | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-cache madison kubeadm | head -n 5

# 3. Upgrade kubeadm (exact patch version from madison, e.g., 1.35.0-1.1)
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm=<TARGET_PKG_VERSION>
sudo apt-mark hold kubeadm

# 4. Plan and apply control-plane upgrade
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v<TARGET_VERSION> -y

# 5. Upgrade kubelet & kubectl
sudo apt-mark unhold kubelet kubectl
sudo apt-get install -y kubelet=<TARGET_PKG_VERSION> kubectl=<TARGET_PKG_VERSION>
sudo apt-mark hold kubelet kubectl

# 6. Restart kubelet and uncordon
sudo systemctl daemon-reload
sudo systemctl restart kubelet
kubectl uncordon <control-plane-node>
```

### Part B: Worker Node
```bash
# On control plane (or admin workstation):
kubectl drain <worker-node> --ignore-daemonsets --delete-emptydir-data

# SSH to <worker-node>:
TARGET_MINOR="v1.35"
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${TARGET_MINOR}/deb/ /" \
  | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update

sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm=<TARGET_PKG_VERSION>
sudo apt-mark hold kubeadm

sudo kubeadm upgrade node

sudo apt-mark unhold kubelet kubectl
sudo apt-get install -y kubelet=<TARGET_PKG_VERSION> kubectl=<TARGET_PKG_VERSION>
sudo apt-mark hold kubelet kubectl

sudo systemctl daemon-reload
sudo systemctl restart kubelet

# Back on control plane:
kubectl uncordon <worker-node>
kubectl get nodes
```

---

## Drill 3: `etcd` Snapshot Backup & Offline Restore

### 1. Read Endpoints & TLS Paths from Static Pod Manifest
```bash
sudo grep -E 'listen-client-urls|trusted-ca-file|cert-file|key-file|data-dir' \
  /etc/kubernetes/manifests/etcd.yaml
```
Standard kubeadm paths:
- `--cacert=/etc/kubernetes/pki/etcd/ca.crt`
- `--cert=/etc/kubernetes/pki/etcd/server.crt`
- `--key=/etc/kubernetes/pki/etcd/server.key`
- `--endpoints=https://127.0.0.1:2379`

### 2. Verify Health & Take Snapshot Backup
```bash
ETCDCTL_API=3 sudo etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  endpoint health

ETCDCTL_API=3 sudo etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/etcd-backup.db

# Verify snapshot integrity (use etcdutl; older clusters may use etcdctl)
sudo etcdutl snapshot status /opt/etcd-backup.db --write-out=table
```

### 3. Offline Restore to a **Fresh** `--data-dir`
> **Exam Trap:** Never overwrite `/var/lib/etcd` in place while `etcd` is running. Always restore into a **new** directory (e.g., `/var/lib/etcd-restored`) and update `hostPath.path` in `/etc/kubernetes/manifests/etcd.yaml`.

```bash
# Restore snapshot offline (etcdutl does not need certs for local restore)
sudo etcdutl snapshot restore /opt/etcd-backup.db \
  --data-dir=/var/lib/etcd-restored

# Back up original manifest
sudo cp /etc/kubernetes/manifests/etcd.yaml /tmp/etcd.yaml.bak

# Update ONLY the etcd-data hostPath (leave /etc/kubernetes/pki/etcd unchanged!)
sudo vi /etc/kubernetes/manifests/etcd.yaml
# Under spec.volumes -> name: etcd-data:
#   hostPath:
#     path: /var/lib/etcd-restored
#     type: DirectoryOrCreate
```

> **Note:** When you save `/etc/kubernetes/manifests/etcd.yaml`, `kubelet` automatically recreates the `etcd` static Pod. Allow 30–60 seconds for `etcd` and `kube-apiserver` to reconnect.

### 4. Verify After Restore
```bash
sudo crictl ps | grep -E 'etcd|kube-apiserver'
kubectl get nodes
kubectl get pods -A
```

---

## Drill 4: Control Plane & Worker Node Troubleshooting

### A. Worker Node `NotReady` (`kubelet` / `systemd`)
```bash
# 1. Inspect node conditions from control plane
kubectl describe node <worker-node> | grep -A 10 Conditions

# 2. SSH to <worker-node> and inspect kubelet
sudo systemctl status kubelet
sudo journalctl -u kubelet -xe --no-pager | tail -n 60

# 3. Common fixes:
sudo swapoff -a
sudo systemctl daemon-reload
sudo systemctl enable --now kubelet

# 4. Verify
kubectl get nodes
```

### B. Control Plane Down (`crictl` & Broken Static Pod Manifests)
When `kubectl` returns `connection refused` on port `6443`, use `crictl` directly on the control-plane node:
```bash
# Find stopped/crashing control-plane containers
sudo crictl ps -a
sudo crictl pods

# Read logs of the failing container (e.g., kube-apiserver or etcd)
sudo crictl logs <CONTAINER_ID>

# Inspect static Pod manifests
ls -la /etc/kubernetes/manifests/
cat /var/lib/kubelet/config.yaml | grep staticPodPath
```

**Classic Exam Failure Patterns in `/etc/kubernetes/manifests/`:**
1. **Wrong `etcd` port in `kube-apiserver.yaml`:** `--etcd-servers=https://127.0.0.1:2380` (peer port) instead of **`2379`** (client port). Fix with:
   ```bash
   sudo sed -i 's/:2380/:2379/g' /etc/kubernetes/manifests/kube-apiserver.yaml
   ```
2. **Wrong certificate path / typo in flag name** in `kube-apiserver.yaml`, `kube-controller-manager.yaml`, or `kube-scheduler.yaml`. Compare against `ls /etc/kubernetes/pki/` and `sudo journalctl -u kubelet -xe`.
3. **Invalid YAML indentation** in a static Pod manifest (kubelet silently skips parsing it — check `journalctl -u kubelet`).
4. **Creating/removing a Static Pod manually:** Write YAML to `/etc/kubernetes/manifests/static-web.yaml` → kubelet creates `static-web-<node>`. `kubectl delete pod` will only recreate it; delete the **file** to remove the Pod permanently.

### C. Expired Cluster Certificates (`kubeadm certs`)
```bash
# 1. Check expiration dates
sudo kubeadm certs check-expiration

# 2. Renew all control-plane certificates
sudo kubeadm certs renew all

# 3. Force static Pods to pick up the new certs
sudo mv /etc/kubernetes/manifests/*.yaml /tmp/manifests-bak/
sleep 10
sudo mv /tmp/manifests-bak/*.yaml /etc/kubernetes/manifests/

# 4. Refresh admin kubeconfig if needed
sudo cp /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"

# 5. Verify new dates and API health
sudo kubeadm certs check-expiration
kubectl get --raw='/readyz?verbose'
```

### D. API Server Audit Logs (Quick `jq` Pattern)
```bash
# Find audit policy & log path
sudo grep -E 'audit-(policy-file|log-path)' /etc/kubernetes/manifests/kube-apiserver.yaml

# Filter denied requests (401/403) or ConfigMap deletions
sudo jq -c 'select(.responseStatus.code == 403 or (.verb == "delete" and .objectRef.resource == "configmaps")) | {user: .user.username, verb, resource: .objectRef.resource, name: .objectRef.name, code: .responseStatus.code, time: .requestReceivedTimestamp}' <AUDIT_LOG_PATH>
```

---

## Pre-Exam Speed Checklist

- [ ] Can run `dpkg -i`, `systemctl enable --now`, and `sysctl --system` from memory without typos.
- [ ] Remember to `apt-mark unhold` before upgrading and `apt-mark hold` afterward.
- [ ] Always restore `etcd` snapshots to a **new** `--data-dir` and update `hostPath.path` in `/etc/kubernetes/manifests/etcd.yaml`.
- [ ] Remember `2379` = `etcd` client port, `2380` = `etcd` peer port.
- [ ] When `kubectl` is down, go straight to `sudo crictl ps -a`, `sudo crictl logs <id>`, and `sudo journalctl -u kubelet -xe`.
