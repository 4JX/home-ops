<!-- markdownlint-disable MD033 -->

# CloudNativePG

**Project** · [Docs](https://cloudnative-pg.io/docs/1.31/) · [GitHub](https://github.com/cloudnative-pg/cloudnative-pg)<br>
**Helm** · [Chart](https://cloudnative-pg.io/charts/) · [Chart configuration](https://github.com/cloudnative-pg/charts/blob/cloudnative-pg-v0.30.0/charts/cloudnative-pg/values.yaml)

PostgreSQL operator in `cnpg-system`, managing database clusters across namespaces.
The Helm release installs the CRDs and admission webhooks. Per-app databases use
the [CNPG component](../../../components/cnpg/).

## Image catalog

The cluster-wide [postgres catalog](catalog/postgres.yaml) supplies PostgreSQL 19
minimal Trixie images pinned by tag and digest. Its Kustomization depends on the
operator; application database Kustomizations depend on the catalog.

[Renovate](../../../../.renovate/cloudnative-pg.json) tracks timestamped builds
and digests while preserving the PostgreSQL major, image variant, and Debian
release.

**Reference** · [Installation](https://cloudnative-pg.io/docs/1.31/installation_upgrade/) · [Operator configuration](https://cloudnative-pg.io/docs/1.31/operator_conf/) · [Image catalogs](https://cloudnative-pg.io/docs/1.31/image_catalog/)
