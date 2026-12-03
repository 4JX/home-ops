# ExternalDNS

**Project** · [Docs](https://kubernetes-sigs.github.io/external-dns/latest/) · [GitHub](https://github.com/kubernetes-sigs/external-dns)<br>
**API reference** · [CRDpedia](https://crdpedia.dev/projects/external-dns/)

ExternalDNS keeps DNS records aligned with Kubernetes resources. Here it publishes
application routes to Cloudflare, so DNS follows routing configuration without
maintaining records separately.

**Helm** · [Chart values](https://kubernetes-sigs.github.io/external-dns/latest/charts/external-dns/#values)

## Application records

Routes opt into DNS publication, giving applications control over which hostnames
are managed. TXT ownership records distinguish managed records; retaining records
after route removal keeps DNS cleanup deliberate.

**Reference** · [Gateway API source](https://kubernetes-sigs.github.io/external-dns/latest/docs/sources/gateway-api/) · [TXT registry](https://kubernetes-sigs.github.io/external-dns/latest/docs/registry/txt/)

## Cloudflare

Cloudflare credentials need `Zone / DNS / Edit` and `Zone / Zone / Read`
permissions, scoped to the relevant zone. DNS records for LAN services use
DNS-only mode; Cloudflare's public proxy needs a reachable origin.

**Reference** · [Cloudflare provider](https://kubernetes-sigs.github.io/external-dns/latest/docs/tutorials/cloudflare/)
