<!-- markdownlint-disable MD033 -->

# cert-manager

**Project** · [Docs](https://cert-manager.io/docs/) · [GitHub](https://github.com/cert-manager/cert-manager)<br>
**API reference** · [kubespec](https://kubespec.dev/cert-manager) · [CRDpedia](https://crdpedia.dev/projects/cert-manager/) · [Upstream](https://cert-manager.io/docs/reference/api-docs/)

Cert-manager automates certificate issuance and renewal for cluster services.

**Helm** · [Installation](https://cert-manager.io/docs/installation/helm/) · [Chart values](https://artifacthub.io/packages/helm/cert-manager/cert-manager?modal=values)

## Issuance

The [issuer configuration](config/) uses Let's Encrypt with Cloudflare DNS-01
validation.

Cloudflare credentials need `Zone / DNS / Edit`
and `Zone / Zone / Read` permissions, scoped to the relevant zone.

**Reference** · [Issuers](https://cert-manager.io/docs/concepts/issuer/) · [ACME](https://cert-manager.io/docs/configuration/acme/) · [Cloudflare DNS-01](https://cert-manager.io/docs/configuration/acme/dns01/cloudflare/)

## Certificates

[Gateway certificates](../../network/certificates/) live under `network/certificates`;
this directory holds the issuer configuration.

**Reference** · [Certificate resources](https://cert-manager.io/docs/usage/certificate/)
