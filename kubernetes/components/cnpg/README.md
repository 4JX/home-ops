# CNPG component

Each app gets a [PostgreSQL cluster](cluster.yaml) with its own database and
owner. Both instances use `local-path` storage on the same node. The standby
covers upgrades and instance failures.

## Inputs

| Variable | Purpose | Default |
| --- | --- | --- |
| `APP` | Cluster name prefix, database, and owner. | Required |
| `CNPG_MAJOR` | PostgreSQL major from the `postgres` image catalog. | Required |
| `CNPG_CAPACITY` | Storage per instance. | `5Gi` |

## Adding a database

Include the CNPG component in the app's `database/kustomization.yaml`.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
components:
  - ../../../../components/cnpg
```

In `ks.yaml`, set `APP` and `CNPG_MAJOR` on the database's Flux Kustomization.
Point the health check at `${APP}-postgres` in the app's namespace.

```yaml
spec:
  dependsOn:
    - name: cloudnative-pg-catalog
      namespace: cnpg-system
    - name: local-path-provisioner
      namespace: kube-system
  healthChecks:
    - apiVersion: postgresql.cnpg.io/v1
      kind: Cluster
      name: "[APP]-postgres"
      namespace: "[NAMESPACE]"
  # kstatus does not read CNPG's Ready condition on its own
  healthCheckExprs:
    - apiVersion: postgresql.cnpg.io/v1
      kind: Cluster
      current: status.conditions.exists(c, c.type == 'Ready' && c.status == 'True')
  postBuild:
    substitute:
      APP: "[APP]"
      CNPG_MAJOR: "[MAJOR]"
```

For example, [wg-portal](../../apps/vpn/wg-portal/database/kustomization.yaml)
uses `APP: wgportal` and `CNPG_MAJOR: "19"`. In its [`ks.yaml`](../../apps/vpn/wg-portal/ks.yaml),
`wg-portal-database` waits for `wgportal-postgres` in `vpn`. The app lists
`wg-portal-database` in `spec.dependsOn`.

## Resources

| Resource | Name |
| --- | --- |
| Cluster | `${APP}-postgres` |
| Bootstrapped database and owner | `${APP}` |
| Read/write Service (primary) | `${APP}-postgres-rw` |
| Read-only Service (replicas only) | `${APP}-postgres-ro` |
| Read Service (primary or replicas) | `${APP}-postgres-r` |
| Generated credential Secret | `${APP}-postgres-app` |
| Generated CA Secret | `${APP}-postgres-ca` |

## Connecting from an app

The `uri` key in the generated Secret contains the connection string for the
read/write Service. [wg-portal](../../apps/vpn/wg-portal/app/helmrelease.yaml)
uses it directly in the app-template container's `env` block.

```yaml
env:
  WG_PORTAL_DATABASE_DSN:
    valueFrom:
      secretKeyRef:
        name: wgportal-postgres-app
        key: uri
```

**Reference** · [CNPG bootstrap](https://cloudnative-pg.io/docs/1.31/bootstrap/) · [Image catalogs](https://cloudnative-pg.io/docs/1.31/image_catalog/) · [Database management](https://cloudnative-pg.io/docs/1.31/declarative_database_management/)
