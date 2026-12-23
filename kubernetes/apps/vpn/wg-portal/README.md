# WireGuard Portal

**Project** · [Docs](https://wgportal.org/latest/) · [GitHub](https://github.com/h44z/wg-portal)

Private access to `*.i.${CLUSTER_DOMAIN}` routes on
[envoy-vpn](../../network/envoy-gateway/). Users sign in through
[Authelia](../../security/authelia/) and create their own peers.

```text
peer ── UDP 51820 ─▶ 192.168.1.120 ─▶ wg-portal pod (wg0 10.44.0.1)
                                        ├─ :53  k8s_gateway sidecar
                                        │        i.${CLUSTER_DOMAIN} → HTTPRoutes → envoy-vpn ClusterIP
                                        │        everything else     → Cloudflare DoH
                                        └─ forward TCP 443, masqueraded → envoy-vpn
```

| | |
| --- | --- |
| Endpoints | WireGuard at `vpn.${CLUSTER_DOMAIN}:51820` (`192.168.1.120`) with the web UI at `https://vpn.i.${CLUSTER_DOMAIN}` |
| Configuration | [config.yaml](app/config/config.yaml), plus `wg0` and the first peer from [bootstrap.sh](app/config/bootstrap.sh) |
| Secrets | [wg-portal-secret](app/secret.sops.yaml): admin, web, database encryption, WireGuard and OIDC secrets |
| PostgreSQL | `wgportal-postgres`, from [database/](database/) |
| Peer defaults | DNS `10.44.0.1` + `AllowedIPs` for the tunnel and Service CIDR, set in [bootstrap.sh](app/config/bootstrap.sh) |
| Bootstrap peer | `10.44.0.2`, a device importing `inputs.home-ops.nixosModules.bootstrap-vpn-client` and setting `local.home-ops.bootstrap-vpn-client.enable = true`. The client requires sops-nix. |
| DNS | [Corefile](app/config/Corefile): the private zone for HTTPRoutes, everything else to Cloudflare over DoH |
| Firewall | [wireguard.nft](app/config/wireguard.nft): peers reach DNS and HTTPS on Services. [CiliumNetworkPolicy](app/helmrelease.yaml): in the cluster, that HTTPS reaches only envoy-vpn |
| OIDC | Client of Authelia for `wg_portal_user` and `wg_portal_admin` members, the latter as portal admins |
| Container | Root with `NET_ADMIN` in the host user namespace, for `wg0` and nftables |
| Host | [wg-portal.host.nix](wg-portal.host.nix): `wireguard` module and the `net.ipv4.ip_forward` sysctl |
| Depends on | `wg-portal-database`, `network/envoy-gateway-config` |

**Reference** · [Configuration](https://wgportal.org/latest/documentation/configuration/overview/) · [REST API](https://wgportal.org/latest/documentation/rest-api/api-doc/) · [k8s_gateway](https://github.com/k8s-gateway/k8s_gateway#readme)
