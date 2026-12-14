# Valkey component

Each app gets one [Valkey instance](helmrelease.yaml) for sessions.

## Inputs

| Input | Value | Purpose |
| --- | --- | --- |
| Flux substitution | `APP` | Resource names and client selection. |
| App-supplied Secret | `${APP}-valkey-secret`, key `password` | Shared by Valkey and the app. |
| Client pod label | `app.kubernetes.io/name: ${APP}` | Cilium allows matching pods on TCP 6379. |

## Adding Valkey

Include the Valkey component and the app's encrypted password Secret in
`database/kustomization.yaml`.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
components:
  - ../../../../components/valkey
resources:
  - ./secret.sops.yaml
```

In `ks.yaml`, set `APP` to match the client pod label. Add the Valkey
HelmRelease to the database Kustomization's health checks.

```yaml
spec:
  dependsOn:
    - name: local-path-provisioner
      namespace: kube-system
  healthChecks:
    - apiVersion: helm.toolkit.fluxcd.io/v2
      kind: HelmRelease
      name: "[APP]-valkey"
      namespace: "[NAMESPACE]"
  postBuild:
    substitute:
      APP: "[APP]"
```

[Authelia](../../apps/security/authelia/database/kustomization.yaml) includes
Valkey alongside CNPG. In [`ks.yaml`](../../apps/security/authelia/ks.yaml),
`authelia-database` waits for both `authelia-valkey` and `authelia-postgres`
in `security`. The app lists `authelia-database` in `spec.dependsOn`.

## Resources

| Resource | Name |
| --- | --- |
| HelmRelease / Deployment | `${APP}-valkey` |
| ClusterIP Service (TCP 6379) | `${APP}-valkey` |
| ConfigMap / PVC | `${APP}-valkey` |
| CiliumNetworkPolicy | `${APP}-valkey` |
| Required Secret | `${APP}-valkey-secret` |

Reloader restarts Valkey when the ConfigMap or password Secret changes.

## Connecting from an app

[Authelia's session configuration](../../apps/security/authelia/app/config/configuration.yml)
uses the Valkey Service as its Redis endpoint.

```yaml
session:
  redis:
    host: authelia-valkey.security.svc.cluster.local
    port: 6379
```

The [app's HelmRelease](../../apps/security/authelia/app/helmrelease.yaml)
reads the password from the same Secret as Valkey.

```yaml
env:
  AUTHELIA_SESSION_REDIS_PASSWORD:
    valueFrom:
      secretKeyRef:
        name: authelia-valkey-secret
        key: password
```

**Reference** · [Valkey](https://valkey.io/) · [Persistence](https://valkey.io/topics/persistence/) · [Security](https://valkey.io/topics/security/) · [App template](https://bjw-s-labs.github.io/helm-charts/docs/app-template/)
