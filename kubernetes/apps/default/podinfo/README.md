# Cloudflare DNS and HTTPS proof of concept

This example uses cert-manager, ExternalDNS and the existing Envoy Gateway to
serve Podinfo at `https://podinfo.${BASE_DOMAIN}` from the LAN. Set `BASE_DOMAIN`
once in the encrypted cluster-settings Secret to your Cloudflare zone. The
public DNS record points to `192.168.1.120` with
Cloudflare proxying disabled; this does not make the server reachable from the
internet. Clients must be on the LAN (or have a route to it).

ExternalDNS creates the address record and a TXT ownership record. Cert-manager
uses temporary DNS-01 TXT records to obtain and renew a Let's Encrypt certificate.
The Gateway terminates TLS with the generated `network/base-domain-tls` Secret and
routes requests to Podinfo. A shared Gateway route redirects all HTTP hostnames
to HTTPS on port 443.
Podinfo's workload, Service and HTTPS route live in `default`; the route attaches
to the shared Gateway in `network`. The global redirect route lives in `network`.

The controller layout follows the local onedr0p reference, with SOPS Secrets in
place of External Secrets. It omits monitoring integrations, certificate export,
Cloudflare Tunnel and multiple gateways. The separate `network/certificates`
configuration requests the base domain and its wildcard. Charts are pinned by
tag and digest.
Home-operations container images and chart mirrors are used where available,
following onedr0p's convention. ExternalDNS uses the home-operations chart mirror;
Podinfo uses its upstream chart and image because neither home-operations catalog
publishes Podinfo. Cert-manager uses its upstream chart and images as in the
reference configuration.

## Cloudflare tokens

Create two API tokens named, for example, `home-ops-cert-manager` and
`home-ops-external-dns`. Each needs `Zone / DNS / Edit` and `Zone / Zone / Read`,
restricted to your specific zone. Use API tokens rather than the Global API Key.
One shared token works, but separate tokens support independent rotation and
revocation. Both still have DNS edit permissions over that zone; separate tokens
do not restrict each controller to particular record names.

Cloudflare must be authoritative for the zone. No A record or inbound port
forwarding is needed for DNS-01 certificate validation.

## Configure and activate

The cert-manager controller can install immediately. Its issuer configuration
and ExternalDNS are deliberately suspended until real settings are supplied.
Certificate issuance depends on the issuer configuration; Gateway configuration
waits for the certificate, so Gateway updates and Podinfo also remain pending.
An already-applied HTTP Gateway stays
in place while the dependency is pending.

1. Verify `.sops.yaml` has your intended personal and cluster age recipients.
   The cluster recipient is currently labelled as a placeholder. Bootstrap Flux
   with its matching private key as described in `../../flux-system/README.md`.
   The committed Secret files contain encrypted example settings and placeholder
   tokens, encrypted to the recipients currently in `.sops.yaml`.

2. Set `stringData.BASE_DOMAIN` to your Cloudflare zone in the single encrypted
   settings source:

   ```sh
   sops kubernetes/apps/flux-system/cluster-settings/app/base/secret.sops.yaml
   ```

   The issuer, DNS filter, certificate and route all reference `${BASE_DOMAIN}`.
   The independent settings reconciliation applies copies of the Secret in the
   consumer namespaces before those app reconciliations run. No manual creation
   of this settings Secret is needed. Reserve `192.168.1.120` outside DHCP and
   ensure the host mounts required by the Nix module exist.

3. Edit each Secret locally with SOPS and replace `stringData.api-token` with
   that controller's token. Do not paste tokens into chat or put plaintext tokens
   in Git:

   ```sh
   sops kubernetes/apps/cert-manager/cert-manager/config/secret.sops.yaml
   sops kubernetes/apps/network/external-dns/app/secret.sops.yaml
   ```

   After correcting recipients, use `sops updatekeys <file>` on all three files so
   the real cluster identity can decrypt them. If you cannot decrypt the examples,
   recreate each file through `sops <file>` after removing the old placeholder
   file, preserving this structure and the appropriate Secret name (for settings,
   use name `cluster-settings` and `BASE_DOMAIN` instead of `api-token`, and label
   the Secret `reconcile.fluxcd.io/watch: Enabled`):

   ```yaml
   apiVersion: v1
   kind: Secret
   metadata:
     name: cert-manager-cloudflare # external-dns-cloudflare for ExternalDNS
   type: Opaque
   stringData:
     api-token: YOUR_TOKEN
   ```

4. Change `suspend: true` to `suspend: false` in
   `kubernetes/apps/cert-manager/cert-manager/ks.yaml` (the config Kustomization)
   and `kubernetes/apps/network/external-dns/ks.yaml`. Commit the configured
   manifests and encrypted Secrets, then push to the branch Flux reconciles.

The issuer uses Let's Encrypt production so the final certificate is trusted.
For issuance troubleshooting, temporarily use the staging directory URL
`https://acme-staging-v02.api.letsencrypt.org/directory` and a distinct issuer
name and ACME account Secret. Staging certificates are not browser-trusted.

## Verify

```sh
flux get kustomizations -A
flux get helmreleases -A
kubectl -n flux-system wait kustomization/cluster-settings --for=condition=Ready --timeout=5m
kubectl wait clusterissuer/letsencrypt-production --for=condition=Ready --timeout=5m
kubectl -n network wait certificate/base-domain --for=condition=Ready --timeout=10m
kubectl -n network get gateway envoy-external
kubectl -n network get httproute https-redirect
kubectl -n default get httproute podinfo
kubectl -n network logs deployment/external-dns --tail=100
BASE_DOMAIN="$(kubectl -n network get secret cluster-settings -o jsonpath='{.data.BASE_DOMAIN}' | base64 --decode)"
dig @1.1.1.1 "podinfo.${BASE_DOMAIN}" A +short
curl -I "http://podinfo.${BASE_DOMAIN}"
curl "https://podinfo.${BASE_DOMAIN}"
```

DNS should return `192.168.1.120`; HTTP should redirect to HTTPS, and HTTPS should
return Podinfo's response without disabling certificate validation. The HTTPS
route should report `Accepted=True` and `ResolvedRefs=True` for the Envoy parent.
Check Cloudflare for the DNS-only A record and the `k8s.home-ops.` ownership TXT
record. Some LAN resolvers block public DNS responses containing private IPs;
if so, use this to test routing and TLS independently of client DNS:

```sh
curl --resolve "podinfo.${BASE_DOMAIN}:443:192.168.1.120" "https://podinfo.${BASE_DOMAIN}"
```

ExternalDNS only watches HTTPRoutes explicitly annotated
`external-dns.home-ops/enabled: "true"` attached to `network/envoy-external`, within the
configured domain filter. Its `upsert-only` policy leaves records behind when a
route is deleted; remove the proof-of-concept A and ownership TXT records
manually when retiring it. Keep `txtOwnerId` stable while it manages records.

No live deployment or Cloudflare API operation is performed by preparing these
files. Public internet access would additionally need a reachable public origin
and forwarding, or a separately configured tunnel.

## Documentation

- [cert-manager Cloudflare DNS-01](https://cert-manager.io/docs/configuration/acme/dns01/cloudflare/)
- [ExternalDNS Cloudflare provider](https://kubernetes-sigs.github.io/external-dns/latest/docs/tutorials/cloudflare/)
- [ExternalDNS Gateway API sources](https://kubernetes-sigs.github.io/external-dns/latest/docs/sources/gateway-api/)
