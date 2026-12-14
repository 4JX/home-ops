<!-- markdownlint-disable MD033 -->

# Flux

**Project** · [Docs](https://fluxcd.io/flux/) · [GitHub](https://github.com/fluxcd/flux2)<br>
**API reference** · [kubespec](https://kubespec.dev/flux) · [doc.crds.dev](https://doc.crds.dev/github.com/fluxcd/flux2) · [CRDpedia](https://crdpedia.dev/projects/flux/)

Flux keeps Kubernetes resources in sync with Git. This cluster tracks the
repository's `main` branch at `kubernetes/apps`.

## Flux Operator

**Project** · [Docs](https://fluxoperator.dev/docs/) · [GitHub](https://github.com/controlplaneio-fluxcd/flux-operator)

Flux Operator manages the Flux controllers through a FluxInstance. The
[Operator release](flux-operator/app/helmrelease.yaml) uses the
[flux-operator chart](https://fluxoperator.dev/docs/charts/flux-operator/) to
install the operator; the [Instance release](flux-operator/instance/helmrelease.yaml)
uses [flux-instance](https://fluxoperator.dev/docs/charts/flux-instance/) to
define the controller distribution, Git sync, and controller patches.

**Configuration** · [Controllers](https://fluxoperator.dev/docs/instance/controllers/) · [Cluster sync](https://fluxoperator.dev/docs/instance/sync/) · [Customization](https://fluxoperator.dev/docs/instance/customization/)

## Application sources

The [ArtifactGenerator](artifactgenerator.yaml) splits the repository into
application source artifacts named after each app. Each artifact contains the
app directory and shared components. Application Kustomizations reference their
artifact through `sourceRef`.

**Reference** · [ArtifactGenerator](https://fluxcd.io/flux/components/source/artifactgenerators/) · [Kustomization](https://fluxcd.io/flux/components/kustomize/kustomizations/) · [HelmRelease](https://fluxcd.io/flux/components/helm/helmreleases/)

## Secrets

SOPS-encrypted manifests use the personal and cluster age recipients defined in
[`.sops.yaml`](../../../.sops.yaml). The FluxInstance enables decryption for the
root and child Kustomizations, with `flux-system/sops-age` supplying the
controller's default private key.

**Guide** · [SOPS decryption](https://fluxcd.io/flux/guides/mozilla-sops/)

### Cluster settings

The [substitutions component](../../components/substitutions/) contains a
`cluster-settings` ConfigMap shared by the `cert-manager`, `default`, `network`,
and `security` namespaces. Namespace Kustomizations create local copies;
applications consume them through `postBuild.substituteFrom`.

**Reference** · [Post-build substitution](https://fluxcd.io/flux/components/kustomize/kustomizations/#post-build-variable-substitution)
