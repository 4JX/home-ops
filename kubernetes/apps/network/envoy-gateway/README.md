<!-- markdownlint-disable MD033 -->

# Envoy Gateway

**Project** · [Docs](https://gateway.envoyproxy.io/docs/) · [GitHub](https://github.com/envoyproxy/gateway)<br>
**API reference** · [kubespec](https://kubespec.dev/envoy-gateway) · [CRDpedia](https://crdpedia.dev/projects/envoy-gateway/)

Envoy Gateway provides the shared entry point for application traffic using Kubernetes Gateway API.

**Helm** · [Chart configuration](https://gateway.envoyproxy.io/docs/install/gateway-helm-api/)

## Routing & TLS

Both gateways use the [shared GatewayClass](gateway/shared/). Application routes live alongside their workloads. [cert-manager](../../cert-manager/cert-manager/) handles certificate issuance and renewal.

- [`envoy-external`](gateway/external/) serves public routes through [Cloudflare Tunnel](../cloudflare-tunnel/).
- [`envoy-vpn`](gateway/vpn/) serves `*.i.${CLUSTER_DOMAIN}` on a ClusterIP, reached over [WireGuard](../../vpn/wg-portal/).

The [shared `ClientTrafficPolicy`](gateway/shared/clienttrafficpolicy.yaml) configures some sane security defaults.

## Cloudflared tunneling

`cloudflared` uses it's own listener on `envoy-external` (`https-cf-tunnel`) to enable relatively isolated [client IP detection](gateway/external/clienttrafficpolicy.yaml) via [`CF-Connecting-IP`](https://developers.cloudflare.com/fundamentals/reference/http-headers/#cf-connecting-ip), enforced by the [`CiliumNetworkPolicy`](gateway/external/ciliumnetworkpolicy.yaml).

**Reference** · [Gateway API docs](https://gateway-api.sigs.k8s.io/) · [HTTP routing](https://gateway.envoyproxy.io/docs/tasks/traffic/http-routing/) · [Routes across namespaces](https://gateway-api.sigs.k8s.io/guides/multiple-ns/) · [TLS](https://gateway-api.sigs.k8s.io/guides/tls/)

**Gateway API reference** · [kubespec](https://kubespec.dev/gateway-api) · [Upstream](https://gateway-api.sigs.k8s.io/reference/spec/)
