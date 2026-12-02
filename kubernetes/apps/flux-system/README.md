# Flux and Flux Operator

Flux Operator manages controller installation through a FluxInstance. Flux then
reconciles the public repository's `main` branch, starting at
`kubernetes/apps`. Local edits take effect through Git reconciliation after they
reach that branch. The Instance uses the `medium` controller size preset.

## Application artifacts

The root Kustomization reads the `flux-system` GitRepository and applies
namespaces, the `apps` ArtifactGenerator and application Kustomizations.
Source-watcher generates an ExternalArtifact for every
`kubernetes/apps/<namespace>/<app>` directory. Each artifact is named after the
directory and lives in the application's namespace. For example, the
`media-storage` Kustomization reads the `storage` artifact in `media`.

Artifacts preserve repository paths and include shared `kubernetes/components`
when that directory exists. Unrelated application edits do not change another
app's artifact content; shared component edits can affect all artifacts. Child
Kustomizations retry failures every two minutes and still reconcile on their
normal intervals. Separate artifacts have separate revisions, so dependencies
must express readiness rather than assume every app applies the same Git commit.

The Operator and Instance share the `flux-operator` artifact. Their HelmReleases
are under `flux-operator/app` and `flux-operator/instance`, respectively.

## Chart sources

Each HelmRelease declares its chart URL, tag, digest, and values. The inline
`spec.chart.kind: OCIRepository` format requires Flux 2.10 or later. The digest
selects the immutable chart artifact. For Flux itself, the Instance's
`distribution.artifact` selects the controller manifest bundle;
`distribution.version` constrains which Flux version it uses. Renovate groups
the Operator chart, Instance chart, and bundle updates together.

The Operator and Instance Kustomizations have pruning disabled: deleting their
manifests from Git does not uninstall them. Neither waits for managed-resource
health checks. Chart-generated network policies are disabled for both.

## Bootstrap

After activating the [host module](../../../nix/), run from a current checkout
with the k3s kubeconfig selected:

```sh
SOPS_AGE_KEY_FILE=/path/to/home-ops.agekey mise run //bootstrap:cluster
```

Mise waits for the API, applies the Flux namespace and ensures its SOPS key
exists, then runs the [bootstrap Helmfile](../../../bootstrap/helmfile/apps.yaml).
Helmfile's dependency graph installs Cilium, waits for node readiness before the
Operator, and waits for the FluxInstance CRD before installing the Instance.
Its templates read chart digests and values from the same HelmReleases Flux
manages, using the current checkout directly. Like the reference setup, reruns
reapply the releases through `helmfile sync`. Routine changes belong in Git and
Flux. Completion means the initial releases
were installed, while Flux continues reconciling asynchronously.

The `SOPS_AGE_KEY_FILE` variable creates or updates the `sops-age` Secret in
`flux-system`, including on reruns. Omit it when the Secret already exists; bootstrap fails
early if no key Secret is available. Bootstrap does not
verify that all Flux reconciliations or SOPS decryptions have succeeded.

## Secrets

The `sops-age` Secret supplies the controller's default age key. The Instance
enables SOPS decryption on the root Kustomization and patches its children to
enable it too, so they do not each need a Secret reference. A Kustomization's
explicit `decryption.secretRef` overrides that default.

The repository's `.sops.yaml` encrypts `data` and `stringData` in
`kubernetes/**/*.sops.yaml` files to two recipients: the personal identity for
local editing and the cluster identity for Flux. Generate the cluster identity
outside the repository and set its public recipient in `.sops.yaml`:

```sh
age-keygen -o /secure/path/home-ops.agekey
age-keygen -y /secure/path/home-ops.agekey
```

Supply the matching private key through bootstrap. Keep it outside Git and
retain a recoverable copy; the public recipient alone cannot decrypt data.
Encrypted manifests must also be included in their component's
`kustomization.yaml` to be reconciled.

## Encrypted cluster settings

`cluster-settings/app/base/secret.sops.yaml` is the single source for shared
settings such as `BASE_DOMAIN`. Edit it with SOPS; its committed domain is an
encrypted example value. The `cluster-settings` Kustomization decrypts and
applies copies in `cert-manager`, `network` and `default` using namespace overlays.
It has no substitutions or dependencies on its consumers, so it can run first.

Each application Kustomization that uses shared settings explicitly declares
`postBuild.substituteFrom` referencing its namespace's `cluster-settings` Secret,
and a dependency on `flux-system/cluster-settings` in its `ks.yaml`.
Flux only supports same-namespace substitution references; the overlays avoid
duplicating the encrypted source while satisfying that requirement. When adding
a consumer namespace, add a namespace overlay to the settings app too.

Secret changes trigger consumer reconciliation through the
`reconcile.fluxcd.io/watch: Enabled` label. Missing settings Secrets fail
reconciliation, and strict substitution rejects undefined variable names.
The root and settings reconciliations do not read these settings, avoiding a
circular dependency. The domain remains visible in rendered cluster resources,
DNS and certificate-transparency logs; encryption keeps its source private in Git.

## Source watcher recovery

If source-watcher cannot produce artifacts, temporarily change the Operator and
Instance Kustomizations to read the GitRepository so they can apply a repair:

```sh
kubectl -n flux-system patch kustomization flux-operator --type=merge \
  -p '{"spec":{"sourceRef":{"kind":"GitRepository","name":"flux-system","namespace":"flux-system"}}}'
kubectl -n flux-system patch kustomization flux-instance --type=merge \
  -p '{"spec":{"sourceRef":{"kind":"GitRepository","name":"flux-system","namespace":"flux-system"}}}'
```

Reconcile those Kustomizations after the repair reaches Git. The root continues
to read Git and restores their artifact references on its next reconciliation.

## Documentation

- [ArtifactGenerator source decomposition](https://fluxcd.io/flux/components/source/artifactgenerators/)
- [Flux Instance chart and distribution settings](https://fluxoperator.dev/docs/charts/flux-instance/)
- [Flux Operator configuration](https://fluxoperator.dev/docs/)
- [HelmRelease chart sources and lifecycle](https://fluxcd.io/flux/components/helm/helmreleases/)
- [Kustomization pruning, health checks, and decryption](https://fluxcd.io/flux/components/kustomize/kustomizations/)
- [SOPS with Flux](https://fluxcd.io/flux/guides/mozilla-sops/)
