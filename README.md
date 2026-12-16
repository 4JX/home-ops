<!-- markdownlint-disable MD033 MD041 -->

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/tilde-dark.svg">
  <img src=".github/assets/tilde-light.svg" alt="tilde — home operations" width="420">
</picture>

<!-- markdownlint-disable-next-line MD036 -->
*A home for my services, and an excuse to play with NixOS and Kubernetes*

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
**[Notebook](https://4jx.github.io/home-ops/)** &nbsp;·&nbsp;
**[Layout](#repository-layout)** &nbsp;·&nbsp;
**[The setup](#the-setup)** &nbsp;·&nbsp;
**[Thanks](#thanks)**

</div>

<br>

## Overview

A unified configuration for all my self-hosted needs. Runs on a single
node, with the host configuration, apps, and automation all kept in Git.

## Repository layout

```sh
.
├── bootstrap/         # Initial networking and Flux installation
├── docs/site/         # Public notebook (see docs/notebook.md)
├── kubernetes/apps/   # Applications grouped by namespace
└── nix/               # NixOS host configuration
```

## The setup

<a id="host-configuration"></a>

### Host

The host runs [NixOS] and uses the [host module][host] to configure [k3s], storage
requirements, and cluster management tools.
[Bootstrap] installs networking and Flux; Flux deploys the remaining applications.

Application-specific host requirements live beside their Kubernetes configuration
in files ending in `.host.nix`, such as
[`cilium.host.nix`](kubernetes/apps/kube-system/cilium/cilium.host.nix).
The host module automatically imports all matching files under `kubernetes/apps/`.

### Kubernetes

The [Kubernetes] cluster runs the apps and their shared services:

- **GitOps.** [Flux][GitOps configuration] deploys and reconciles the
  [applications] from this repository.
- **Networking & access.** [Cilium] provides pod networking, [Envoy Gateway] routes
  application traffic, [ExternalDNS] publishes DNS records, and [cert-manager]
  issues and renews TLS certificates.
- **Storage.** [Local-path provisioner] provisions persistent app storage.
- **Secrets & configuration.** SOPS and age keep secrets encrypted in Git;
  [Flux decrypts them][flux-secrets] in the cluster. [Reloader] restarts annotated
  workloads when their referenced Secrets or ConfigMaps change.

### GitOps & updates

[GitHub Actions] runs [Renovate] to open pull requests for dependency updates.
Flux applies Kubernetes configuration from `main` to the cluster.

## Thanks

Much of this grew out of browsing

- [onedr0p]
- [bjw-s]

and the setups shared by the
[Home Operations community].

[Kubesearch] also provides good references when deciding how to host a new app.

<!-- Projects -->

[github actions]: https://github.com/features/actions
[k3s]: https://k3s.io/
[kubernetes]: https://kubernetes.io/
[nixos]: https://nixos.org/
[renovate]: https://github.com/renovatebot/renovate

<!-- Community -->

[onedr0p]: https://github.com/onedr0p/home-ops
[bjw-s]: https://github.com/bjw-s-labs/home-ops
[home operations community]: https://discord.gg/home-operations
[kubesearch]: https://kubesearch.dev/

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
[reloader]: kubernetes/apps/kube-system/reloader/
