# ExternalDNS

**Project** · [Docs](https://kubernetes-sigs.github.io/external-dns/latest/) · [GitHub](https://github.com/kubernetes-sigs/external-dns)<br>
**API reference** · [CRDpedia](https://crdpedia.dev/projects/external-dns/)

ExternalDNS keeps DNS records aligned with Kubernetes resources. Here it publishes
application routes to Cloudflare, so DNS follows routing configuration without
maintaining records separately.

**Helm** · [Chart values](https://kubernetes-sigs.github.io/external-dns/latest/charts/external-dns/#values)

## Application records

HTTPRoutes attached to `network/envoy-external` publish their hostnames within
`${CLUSTER_DOMAIN}`. TXT ownership records identify records managed by this
cluster; `policy: sync` removes them when the corresponding route is removed.

**Reference** · [Gateway API source](https://kubernetes-sigs.github.io/external-dns/latest/docs/sources/gateway-api/) · [TXT registry](https://kubernetes-sigs.github.io/external-dns/latest/docs/registry/txt/)

### Useful annotations

All keys below use the prefix `external-dns.kubernetes.io/`. Set them under
`metadata.annotations` on the HTTPRoute, except `target`, which goes on its Gateway.
Quote annotation values as strings.

| Annotation suffix | Purpose |
| --- | --- |
| `cloudflare-proxied` | `"false"` for DNS-only; `"true"` for proxied (the default here). |
| `hostname` | DNS names to publish, which clients look up, e.g. `"app.example.com,alias.example.com"`. Prefer HTTPRoute `spec.hostnames` so routing also recognizes them. |
| `target` | Destination the records point to, e.g. `"external.example.com"`. Overrides discovered Gateway addresses; accepts comma-separated hostnames (CNAME) or IPs (A/AAAA). |
| `ttl` | DNS cache lifetime in seconds or a duration, e.g. `"5m"`. For proxied Cloudflare records, omit or use `"1"` (automatic). |
| `controller` | `"none"` excludes the route from ExternalDNS; omit or use `"dns-controller"` to allow processing. |
| `gateway-hostname-source` | `"defined-hosts-only"` uses route spec hostnames; `"annotation-only"` uses annotated names. Default: both. |

**Reference** · [Annotations](https://kubernetes-sigs.github.io/external-dns/latest/docs/annotations/annotations/)

## Cloudflare

Cloudflare credentials need `Zone / DNS / Edit` and `Zone / Zone / Read`
permissions, scoped to the relevant zone. Proxying is enabled by default with
`--cloudflare-proxied`; use `cloudflare-proxied: "false"` on routes that need
DNS-only records, such as LAN-only origins.

**Reference** · [Cloudflare provider](https://kubernetes-sigs.github.io/external-dns/latest/docs/tutorials/cloudflare/)
