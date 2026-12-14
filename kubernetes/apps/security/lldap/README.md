# LLDAP

**Project** · [GitHub](https://github.com/lldap/lldap) · [Configuration](https://github.com/lldap/lldap/blob/v0.6.2/lldap_config.docker_template.toml)

The cluster's user directory: users, passwords and groups, served over LDAP.

| | |
| --- | --- |
| LDAP | `lldap.security.svc.cluster.local:3890` |
| Web UI | `https://lldap.i.${CLUSTER_DOMAIN}` |
| Configuration | Inline in [helmrelease.yaml](app/helmrelease.yaml) |
| Secrets | [lldap-secret](app/secret.sops.yaml): JWT secret, key seed, admin password. [lldap-user-passwords-secret](app/user-passwords.sops.yaml): service user passwords, by user id. |
| PostgreSQL | `lldap-postgres`, from [database/](database/) |
| Accounts | Service users and groups from [bootstrap/](app/bootstrap/), applied by the `bootstrap` sidecar. People and memberships are managed in the web UI |
| Container | `/app/lldap` run directly as non-root |
| Recovery | `LLDAP_KEY_SEED` in lldap-secret |
| Depends on | `lldap-database` |

**Reference** · [Bootstrap provisioning](https://github.com/lldap/lldap/blob/main/example_configs/bootstrap/bootstrap.md) · [CNPG bootstrap](https://cloudnative-pg.io/docs/1.31/bootstrap/)
