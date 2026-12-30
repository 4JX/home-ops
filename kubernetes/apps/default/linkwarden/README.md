# Linkwarden

**Project** · [Docs](https://docs.linkwarden.app/) · [GitHub](https://github.com/linkwarden/linkwarden)

Bookmark manager with full-text search and local copies of saved pages.

| | |
| --- | --- |
| Web UI | `https://linkwarden.${CLUSTER_DOMAIN}` |
| Preserved HTML | Served via `https://linkwarden-content.${CLUSTER_DOMAIN}/` |
| Configuration | Both controllers, routes and Cilium policies in [helmrelease.yaml](app/helmrelease.yaml) |
| Secrets | [linkwarden-secret](app/secret.sops.yaml) holds the signing secret, OIDC client secret and Meilisearch key. |
| PostgreSQL | `linkwarden-postgres` from [database/](database/), with migrations on application startup |
| Storage | `linkwarden-data` at `/data/data` for archives and uploads, `linkwarden-meilisearch` at `/meili_data` for the index |
| Search | Only the Linkwarden controller can reach `linkwarden-meilisearch:7700` |
| OIDC | [Authelia](../../security/authelia/app/config/configuration.yml) admits members of the [LLDAP](../../security/lldap/) group `linkwarden_user` |
| Depends on | `linkwarden-database`, `network/envoy-gateway-config`, `security/authelia` |

**Reference** · [Environment variables](https://docs.linkwarden.app/self-hosting/environment-variables) · [Authelia](https://docs.linkwarden.app/self-hosting/sso-oauth#authelia) · [User content domain](https://docs.linkwarden.app/self-hosting/user-content-domain) · [Non-root execution](https://docs.linkwarden.app/self-hosting/non-root) · [Meilisearch upgrades](https://www.meilisearch.com/docs/resources/migration/updating)
