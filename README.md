# CKA 2026 Practice Bank (Auto-Graded CK-X Exams + Node-Admin Drills)

A unified, deduplicated CKA 2026 exam practice bank built from:
- [`sailor-sh/CK-X`](https://github.com/sailor-sh/CK-X) (simulator runtime)
- [`theplatformlab/CKA-Certified-Kubernetes-Administrator`](https://github.com/theplatformlab/CKA-Certified-Kubernetes-Administrator) (80 scenarios indexed: 67 CKX-compatible, 13 Node-SSH-only)
- [`sandeepkunusoth/cka-prep-2026`](https://github.com/sandeepkunusoth/cka-prep-2026) (18 scenarios indexed: 16 CKX-compatible, 2 Node-SSH-only)
- [`vj2201/CKA-PREP-2025-v2`](https://github.com/vj2201/CKA-PREP-2025-v2) (17 scenarios indexed: 15 CKX-compatible, 2 Node-SSH-only)

## Included Custom Auto-Graded CK-X Exams (`ckx-exams/cka/`)

| Lab ID | Display Name in CK-X | Questions | Duration | Total Marks |
| :--- | :--- | :---: | :---: | :---: |
| `cka-003` | **`cka-003 \| CKA-2026-Practice-Bank-1 (16 Qs)`** | 16 | 120 min | 100 |
| `cka-004` | **`cka-004 \| CKA-2026-Practice-Bank-2 (16 Qs)`** | 16 | 120 min | 100 |
| `cka-005` | **`cka-005 \| CKA-2026-Drill-Networking (10 Qs)`** | 10 | 60 min | 100 |
| `cka-006` | **`cka-006 \| CKA-2026-Drill-Storage-Workloads (10 Qs)`** | 10 | 60 min | 100 |

## Single-Question Practice (`CKA-Individual` — 52 Standalone Labs)
Run `python scripts\build-individual-labs.py` after installing the exams into CK-X to generate all **52** individual auto-graded labs (`cka-003-q01`..`cka-006-q10`, 15 min each) under **Certification Type → CKA Individual Questions** with live search filtering (`cka-004 Q15`, `gateway`, `rbac`, etc.).

## Target Score Strategy (Passing = 66%)
- **Real CKA exam:** ~16 questions, 120 minutes, **66%** required to pass.
- **Safety buffer:** Aim for **14–15 fully solved** (not 10 borderline) so partial-credit edge cases never drop you below 66%.
- **Recommended loop:**
  1. Complete `cka-005` and `cka-006` drill packs until you consistently hit **85%+**.
  2. Run `cka-003` timed (120 min) — review every missed verification check in `answers.md`.
  3. Run `cka-004` timed (120 min).
  4. Practice all OS/node-SSH tasks in [`node-admin-drills/README.md`](node-admin-drills/README.md) (`cri-dockerd`, `kubeadm` upgrade, `etcd` snapshot/restore, `kubelet`/Static Pod recovery).

## Source Indexes
- [`sources-index/platformlab-catalog.md`](sources-index/platformlab-catalog.md)
- [`sources-index/sandeep-2026-catalog.md`](sources-index/sandeep-2026-catalog.md)
- [`sources-index/vj-2025-v2-catalog.md`](sources-index/vj-2025-v2-catalog.md)

## Apply to Any Local CK-X Checkout
```powershell
.\apply-to-ckx.ps1 -CkxPath "E:\cka-practice\CK-X"
Set-Location E:\cka-practice\CK-X
docker compose build facilitator
docker compose up -d
```
