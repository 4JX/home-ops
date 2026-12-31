---
title: TODO
---

## Infrastructure

- [ ] Consider [Terraform flavoured](docs/terraform-opentofu.md) IaC via the [Kubernetes operator](docs/terraform-opentofu.md#opentofu) for things like LLDAP.
- [ ] Look into CNPG backups and recovery. See joryirving's [backups](https://github.com/joryirving/home-ops/tree/f71b9f6515ad6dd18052ed2daaf19d3f89607dcf/kubernetes/components/postgres#backups) and [bootstrap behaviour](https://github.com/joryirving/home-ops/tree/f71b9f6515ad6dd18052ed2daaf19d3f89607dcf/kubernetes/components/postgres#bootstrap-behavior), and onedr0p's [ScheduledBackup](https://github.com/onedr0p/home-ops/blob/5e8ae9d61a9c0b78ecf3f5abe0e9668f445e08ec/kubernetes/components/cnpg/scheduledbackup.yaml) and [initdb component](https://github.com/onedr0p/home-ops/tree/5e8ae9d61a9c0b78ecf3f5abe0e9668f445e08ec/kubernetes/components/cnpg/initdb).
- [ ] Move LAN CIDR range out of 192.168.1.X. There's no reason to stick right beside DHCP.

## Security

- [ ] Consider [Tailscale or Headscale](docs/tailscale-headscale.md) once the [Tailscale Kubernetes Operator features](docs/tailscale-headscale.md#on-kubernetes) work with Headscale 0.30
- [ ] Overhaul network policies before scale gets out of hand
  - Consider something like [bjw-s's label based policies](https://github.com/bjw-s-labs/home-ops/tree/d72db97030927b7f8b7874b7709f2ddfc3d3cc95/kubernetes/apps/kube-system/cilium/netpols) with [defaults](https://github.com/bjw-s-labs/home-ops/blob/d72db97030927b7f8b7874b7709f2ddfc3d3cc95/kubernetes/apps/kube-system/cilium/netpols/allow-dns-egress.yaml) adapting as needed
- [ ] Revisit and perhaps harden mounted file/configmap/secret permissions, user assignments and other relevant knobs
  - After upgrading to Kubernetes 1.38, review [file ownership](https://kubernetes.io/docs/concepts/storage/volumes/#user-ownership-uid) for ConfigMap, Secret and projected volumes (`defaultUser` per volume, `user` per file) and [permissions on `emptyDir` volumes](https://kubernetes.io/docs/tasks/configure-pod-container/configure-emptydir-volume-mode/) (`mode`).
  - See the [app-template 5.5.1 upgrade (PR #17)](https://github.com/4JX/home-ops/pull/17) and the [common library changelog](https://github.com/bjw-s-labs/helm-charts/releases/tag/common-5.5.1#added)..
