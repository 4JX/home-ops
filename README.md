<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/tilde-dark.svg">
  <img src=".github/assets/tilde-light.svg" alt="tilde — home operations" width="420">
</picture>

*A home for my services, and an excuse to play with NixOS and Kubernetes.*

<p>
  <a href="nix/">
    <img
      src="https://img.shields.io/badge/OS-NixOS-61AFEF?style=for-the-badge&amp;labelColor=21252B&amp;logo=nixos&amp;logoColor=C6CCD7"
      alt="OS: NixOS"
      height="32"
    >
  </a>&nbsp;
  <a href="nix/k3s.nix">
    <img
      src="https://img.shields.io/badge/Cluster-k3s-56B6C2?style=for-the-badge&amp;labelColor=21252B&amp;logo=kubernetes&amp;logoColor=C6CCD7"
      alt="Cluster: k3s"
      height="32"
    >
  </a>&nbsp;
  <a href="kubernetes/apps/flux-system/">
    <img
      src="https://img.shields.io/badge/GitOps-Flux-98C379?style=for-the-badge&amp;labelColor=21252B&amp;logo=git&amp;logoColor=C6CCD7"
      alt="GitOps: Flux"
      height="32"
    >
  </a>&nbsp;
  <a href=".renovaterc">
    <img
      src="https://img.shields.io/badge/Updates-Renovate-B57EDC?style=for-the-badge&amp;labelColor=21252B&amp;logo=renovate&amp;logoColor=C6CCD7"
      alt="Updates: Renovate"
      height="32"
    >
  </a>
</p>

**[Overview](#overview)** &nbsp;·&nbsp;
**[Layout](#repository-layout)** &nbsp;·&nbsp;
**[The setup](#the-setup)** &nbsp;·&nbsp;
**[Thanks](#thanks)**

</div>

<br>

## Overview

A unified configuration for all my self-hosted needs. It's a small lab on a single
machine, with the host configuration, apps, and automation all kept in Git.

## Repository layout

```sh
.
├── bootstrap/         # Getting the cluster started
├── kubernetes/apps/   # What runs here, grouped by namespace
└── nix/               # The host underneath it all
```

## The setup

<a id="host-configuration"></a>

### Host

The host runs [NixOS], with a [module][host] that brings up [k3s], connects it to
the local storage, and supplies the tools for working with the cluster.
[Bootstrap] gets networking and Flux running so the rest of the setup can follow.

Application-specific host requirements live beside their Kubernetes configuration
in files ending in `.host.nix`, such as
[`cilium.host.nix`](kubernetes/apps/kube-system/cilium/cilium.host.nix).
The host module automatically imports all matching files under `kubernetes/apps/`.

### Kubernetes

The [Kubernetes] cluster runs the apps and their shared services:

- **GitOps.** [Flux][GitOps configuration] keeps the cluster in sync with this
  repository and handles deployment of the [applications].
- **Networking & access.** [Cilium] connects the workloads, [Envoy Gateway] routes
  requests to them, and [ExternalDNS] and [cert-manager] take care of hostnames
  and HTTPS.
- **Storage.** [Local-path provisioner] handles persistent app data. Downloads and
  media libraries share their own [filesystem][media storage], so files can be
  hardlinked between them instead of copied.
- **Secrets & configuration.** SOPS and age keep secrets encrypted in Git;
  [Flux decrypts them][flux-secrets] in the cluster. [Reloader] helps apps pick up
  changes that need a restart.

### GitOps & updates

[GitHub Actions] runs [Renovate], opening pull
requests when dependencies have new versions. Once Kubernetes changes reach
`main`, Flux picks them up and applies them to the cluster.

## Thanks

Much of this grew out of browsing [onedr0p](https://github.com/onedr0p/home-ops),
[bjw-s](https://github.com/bjw-s-labs/home-ops), and the setups shared by the
[Home Operations community](https://discord.gg/home-operations).
[Kubesearch](https://kubesearch.dev/) is a great place to lose an afternoon finding
something else to self-host.

<!-- Projects -->

[github actions]: https://github.com/features/actions
[k3s]: https://k3s.io/
[kubernetes]: https://kubernetes.io/
[nixos]: https://nixos.org/
[renovate]: https://github.com/renovatebot/renovate

<!-- Repository documentation -->

[applications]: kubernetes/apps/
[bootstrap]: bootstrap/
[cert-manager]: kubernetes/apps/cert-manager/cert-manager/
[cilium]: kubernetes/apps/kube-system/cilium/
[envoy gateway]: kubernetes/apps/network/envoy-gateway/
[externaldns]: kubernetes/apps/network/external-dns/
[flux-secrets]: kubernetes/apps/flux-system/#secrets
[gitops configuration]: kubernetes/apps/flux-system/
[host]: nix/k3s.nix
[local-path provisioner]: kubernetes/apps/kube-system/local-path-provisioner/
[media storage]: kubernetes/apps/media/storage/
[reloader]: kubernetes/apps/kube-system/reloader/
