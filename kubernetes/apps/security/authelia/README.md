# Authelia

**Project** · [Docs](https://www.authelia.com/configuration/) · [GitHub](https://github.com/authelia/authelia)

Central authentication for the cluster: sign-in, MFA and access policy, with
accounts from [LLDAP](../lldap/).

| | |
| --- | --- |
| Portal | `https://auth.${CLUSTER_DOMAIN}` |
| Configuration | [configuration.yml](app/config/configuration.yml) |
| Secrets | [authelia-env-secret](app/secret.sops.yaml): session, storage and OIDC secrets. [authelia-oidc-secret](app/oidc.sops.yaml): OIDC signing key. |
| PostgreSQL | `authelia-postgres`, from [database/](database/) |
| Valkey | `authelia-valkey`, from [database/](database/), for sessions |
| Accounts | From LLDAP, through the `authelia` account [bootstrap](../lldap/app/bootstrap/users.json) creates |
| OIDC | Provider for clients in [configuration.yml](app/config/configuration.yml) |
| Notifications | File at `/tmp/notifications.txt` |
| Depends on | `authelia-database`, `lldap` |

**Reference** · [Environment configuration](https://www.authelia.com/configuration/methods/environment/) · [LLDAP integration](https://www.authelia.com/integration/ldap/lldap/) · [PostgreSQL storage](https://www.authelia.com/configuration/storage/postgres/)
