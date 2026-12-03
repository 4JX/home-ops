# cert-manager

**Project** · [Docs](https://cert-manager.io/docs/) · [GitHub](https://github.com/cert-manager/cert-manager)<br>
**API reference** · [kubespec](https://kubespec.dev/cert-manager) · [CRDpedia](https://crdpedia.dev/projects/cert-manager/) · [Upstream](https://cert-manager.io/docs/reference/api-docs/)

Cert-manager automates certificate issuance and renewal. It supplies certificates
for services in the cluster, including the shared application gateway.

**Helm** · [Installation](https://cert-manager.io/docs/installation/helm/) · [Chart values](https://artifacthub.io/packages/helm/cert-manager/cert-manager?modal=values)

## Issuance

The [issuer configuration](config/) uses Let's Encrypt with Cloudflare DNS-01
validation. DNS validation supports certificates for LAN services without making
those services publicly reachable. Cloudflare credentials need `Zone / DNS / Edit`
and `Zone / Zone / Read` permissions, scoped to the relevant zone.

**Reference** · [Issuers](https://cert-manager.io/docs/concepts/issuer/) · [ACME](https://cert-manager.io/docs/configuration/acme/) · [Cloudflare DNS-01](https://cert-manager.io/docs/configuration/acme/dns01/cloudflare/)

## Certificates

[Shared certificates](../../network/certificates/) are kept separately from the
issuer configuration so consumers can use them independently of how they are issued.

**Reference** · [Certificate resources](https://cert-manager.io/docs/usage/certificate/)
