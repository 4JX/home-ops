---
title: TODO
---

## Infrastructure

- [ ] Consider [Terraform flavoured](docs/terraform-opentofu.md) IaC via the [Kubernetes operator](docs/terraform-opentofu.md#opentofu) for things like LLDAP.
- [ ] Look into CNPG backups and recovery. See joryirving’s [backups](https://github.com/joryirving/home-ops/tree/f71b9f6515ad6dd18052ed2daaf19d3f89607dcf/kubernetes/components/postgres#backups) and [bootstrap behaviour](https://github.com/joryirving/home-ops/tree/f71b9f6515ad6dd18052ed2daaf19d3f89607dcf/kubernetes/components/postgres#bootstrap-behavior), and onedr0p’s [ScheduledBackup](https://github.com/onedr0p/home-ops/blob/5e8ae9d61a9c0b78ecf3f5abe0e9668f445e08ec/kubernetes/components/cnpg/scheduledbackup.yaml) and [initdb component](https://github.com/onedr0p/home-ops/tree/5e8ae9d61a9c0b78ecf3f5abe0e9668f445e08ec/kubernetes/components/cnpg/initdb).

## Security

- [ ] Consider [Tailscale or Headscale](docs/tailscale-headscale.md) once the [Tailscale Kubernetes Operator features](docs/tailscale-headscale.md#on-kubernetes) work with Headscale 0.30
