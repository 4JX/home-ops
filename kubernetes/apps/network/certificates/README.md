# Gateway certificates

[cert-manager](../../cert-manager/cert-manager/) issues separate certificates for
the [external](../envoy-gateway/gateway/external/gateway.yaml) and
[VPN](../envoy-gateway/gateway/vpn/gateway.yaml) HTTPS listeners.

To check the certificates:

```sh
kubectl -n network get certificates -o custom-columns='NAME:.metadata.name,READY:.status.conditions[?(@.type=="Ready")].status,RENEW:.status.renewalTime,EXPIRES:.status.notAfter'
```

**Reference** · [Certificate resources](https://cert-manager.io/docs/usage/certificate/) · [Gateway TLS](https://gateway-api.sigs.k8s.io/guides/tls/)

## Certificate rotation

Certificates use Let's Encrypt [short-lived profile](https://letsencrypt.org/docs/profiles/#shortlived).

| Secret | Names |
| --- | --- |
| `cluster-domain-external-tls` | `${CLUSTER_DOMAIN}`, `*.${CLUSTER_DOMAIN}` |
| `cluster-domain-vpn-tls` | `*.i.${CLUSTER_DOMAIN}` |
