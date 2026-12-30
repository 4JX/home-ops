---
title: Workload identities
tags: [kubernetes, storage]
---

## UID and GID ranges

| Range | Use |
| --- | --- |
| `40000-49999` | Infrastructure and backing services |
| `50000-50999` | Platform applications |
| `51000-58999` | End-user applications |
| `59000-59999` | Shared groups (GID only) |

UID and GID will typically match for the main user and group. For services with a recognizable port below 10000, `40000 + port` is preferred when available.

## Allocations

### Infrastructure

| Workload | UID | GID |
| --- | ---: | ---: |
| [PostgreSQL (CNPG)](https://github.com/4JX/home-ops/blob/main/kubernetes/components/cnpg/cluster.yaml) | `45432` | `45432` |
| [Valkey](https://github.com/4JX/home-ops/blob/main/kubernetes/components/valkey/helmrelease.yaml) | `46379` | `46379` |
| [Meilisearch](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/default/linkwarden/app/helmrelease.yaml) | `47700` | `47700` |

### Platform applications

| Workload | UID | GID |
| --- | ---: | ---: |
| [Authelia](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/security/authelia/app/helmrelease.yaml) | `50001` | `50001` |
| [LLDAP](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/security/lldap/app/helmrelease.yaml) | `50002` | `50002` |
| [Cloudflare Tunnel](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/network/cloudflare-tunnel/app/helmrelease.yaml) | `50003` | `50003` |
| [WG Portal](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/vpn/wg-portal/app/helmrelease.yaml) | `50004` | `50004` |

### End-user applications

| Workload | UID | GID |
| --- | ---: | ---: |
| [Podinfo](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/default/podinfo/app/helmrelease.yaml) | `51001` | `51001` |
| [Linkwarden](https://github.com/4JX/home-ops/blob/main/kubernetes/apps/default/linkwarden/app/helmrelease.yaml) | `51002` | `51002` |

### Shared groups

For access to shared storage through supplementary groups.

> [!info] No shared GIDs have been allocated yet.
