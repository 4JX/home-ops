# Kubernetes

The [NixOS module](../nix/) runs k3s and supplies the tools for
[checkout-based bootstrap](../bootstrap/).
[Flux](apps/flux-system/) reconciles the repository's `main` branch directly at
`apps/`. The root applies namespaces, an ArtifactGenerator and application
Kustomizations. Source-watcher produces an artifact for each application, which
its Kustomizations use to apply the application's resources.

| Configuration | Responsibility |
| --- | --- |
| [Cilium](apps/kube-system/cilium/) | Pod networking, Service forwarding, LAN LoadBalancer addresses |
| [Local-path provisioner](apps/kube-system/local-path-provisioner/) | Application config volumes on the SSD |
| [Media storage](apps/media/storage/) | Static claim for the HDD on `luna` |
| [Envoy Gateway](apps/network/envoy-gateway/) | Shared HTTP entry point for application routes |
| [Flux](apps/flux-system/) | Git reconciliation, Helm releases, SOPS decryption |
| [Reloader](apps/kube-system/reloader/) | Restart opted-in workloads when their Secrets or ConfigMaps change |
| [cert-manager](apps/cert-manager/) | Certificate issuance and renewal through Cloudflare DNS-01 |
| [Certificates](apps/network/certificates/) | Shared certificate for the base domain and its wildcard |
| [ExternalDNS](apps/network/external-dns/) | Cloudflare records for opted-in Gateway routes |

The [Podinfo proof of concept](apps/default/podinfo/) connects DNS, TLS and HTTP
routing. Its issuer configuration and ExternalDNS start suspended until the
encrypted base domain and placeholder tokens are configured. Shared settings
live in one [SOPS-encrypted source](apps/flux-system/cluster-settings/app/base/secret.sops.yaml);
application manifests reference `${BASE_DOMAIN}`.

In each component, `ks.yaml` defines Flux reconciliation and `app/` contains
resources to apply. A `kustomization.yaml` lists files for Kustomize to build;
it is distinct from Flux's `kind: Kustomization` resource.

Flux `dependsOn` checks another Kustomization's readiness. With `wait: false`,
readiness does not include health checks of all applied resources, so it does
not by itself establish that a Helm install has finished.

[Open configuration decisions](TODO.md) cover areas that need a choice before
adding workloads.

## Documentation

- [Reference repository evolution and adoption backlog](../docs/research/2026-12-01-reference-evolution.md)
- [Kubernetes concepts](https://kubernetes.io/docs/concepts/)
- [Flux Kustomization: dependencies and health checks](https://fluxcd.io/flux/components/kustomize/kustomizations/)
- [Kustomize reference](https://kubectl.docs.kubernetes.io/references/kustomize/)
