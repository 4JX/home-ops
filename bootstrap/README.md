# Bootstrap

Run bootstrap from a current repository checkout after enabling the
[NixOS k3s module](../README.md#host-configuration). Nix supplies the tools;
Mise runs the checkout's tasks and Helmfile.

```sh
nix develop
mise trust
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
SOPS_AGE_KEY_FILE=/secure/path/home-ops.agekey mise run //bootstrap:cluster
```

Run as a user with access to the kubeconfig and age key. The host module can
grant kubeconfig access through `local.home-ops.kubeconfigUsers`. If connecting
remotely, use the appropriate kubeconfig instead. Tools are also installed by
the host module, so `nix develop` is optional there.

`bootstrap/mise.toml` runs three stages:

1. Wait for the Kubernetes API.
2. Apply the Flux namespace and create or update `flux-system/sops-age` from
   `SOPS_AGE_KEY_FILE`. Omit that variable when the Secret already exists.
3. Run `helmfile --file helmfile/apps.yaml sync --hide-notes` from `bootstrap/`.

`helmfile/apps.yaml` defines Cilium → Flux Operator → Flux Instance ordering.
Hooks check node readiness before the Operator and CRD establishment before the
Instance. Flux Instance starts the Flux controllers asynchronously. Cert-manager
and all other applications remain Flux-managed through their existing
reconciliation dependencies.

The templates follow onedr0p's directory convention: read each HelmRelease from
`kubernetes/apps/<namespace>/<release>/app/helmrelease.yaml`. Flux Instance has
the single `path: flux-operator/instance` override. Chart digests and values come
directly from those manifests; bootstrap does not maintain separate versions or
copy manifests into the Nix store. The private age key stays outside the checkout.

Bootstrap is for a fresh cluster or rebuild. Like onedr0p's setup, `helmfile sync`
reapplies the releases; it does not skip existing releases. Routine changes belong
in Git and Flux. Bootstrap reads the current checkout, independent of the host's
Nix generation. There is no separate CRD preinstallation stage because subsequent
controllers and their custom resources already have explicit Flux dependencies.

## Inspect without installing

From the repository root:

```sh
helmfile --file bootstrap/helmfile/apps.yaml list
helmfile --file bootstrap/helmfile/apps.yaml build --embed-values
helmfile --file bootstrap/helmfile/apps.yaml template
```

The latter commands can download the pinned charts but do not install them.
