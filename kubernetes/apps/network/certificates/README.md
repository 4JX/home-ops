# Shared certificates

Cert-manager requests a certificate for `${BASE_DOMAIN}` and `*.${BASE_DOMAIN}`
using the `letsencrypt-production` ClusterIssuer. The domain comes from the
namespace's SOPS-managed `cluster-settings` Secret.

The resulting `network/base-domain-tls` Secret is generated and renewed by
cert-manager. Envoy references it for TLS termination. No certificate import,
export or external secret store is involved.

The Flux Kustomization waits for the issuer and settings, then checks that the
Certificate is Ready. Gateway configuration depends on this reconciliation so
the TLS Secret exists before the HTTPS listener is applied.

The wildcard covers direct children such as `podinfo.${BASE_DOMAIN}`; deeper
names need additional certificate names. See the [proof of concept](../../default/podinfo/)
for configuration and verification.
