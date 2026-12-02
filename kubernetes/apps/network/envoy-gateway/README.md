# Envoy Gateway and Gateway API

Envoy Gateway is the controller; the `envoy-external` Gateway creates the proxy Service
and pods that handle application traffic. Its `GatewayClass` selects the
controller and references the `EnvoyProxy` settings for that proxy.

Cilium's single-address LoadBalancer pool supplies `192.168.1.120`. The Gateway
has HTTP and HTTPS listeners on ports 80 and 443. Cert-manager supplies the
`base-domain-tls` Secret for HTTPS through the separate [certificates](../certificates/)
reconciliation; there is no authentication gate. Gateway configuration waits for
that certificate to be Ready. Issuer configuration starts suspended until the
encrypted domain and credentials are configured. See the
[Cloudflare proof of concept](../../default/podinfo/) for configuration and activation.
Public forwarding is configured outside this directory.

Applications attach HTTPRoutes to the `https` listener of
`network/envoy-external`. This listener accepts routes from all namespaces; a
route in another namespace must set its parent's `namespace: network`. Each
route supplies its own hostname and backend Service. The HTTP listener accepts
routes from `network` only and has a shared, hostname-independent 301 redirect
to HTTPS on port 443, preserving the request hostname, path and query.

The EnvoyProxy sets `externalTrafficPolicy: Cluster` for compatibility with
Cilium L2 announcements. Helm installs and upgrades the chart's CRDs through
`CreateReplace`; CRD changes therefore accompany chart upgrades.

## Documentation

- [Envoy Gateway HTTP routing](https://gateway.envoyproxy.io/v1.8/tasks/traffic/http-routing/)
- [Gateway API resource model](https://gateway-api.sigs.k8s.io/concepts/api-overview/)
- [Routes across namespaces](https://gateway-api.sigs.k8s.io/guides/multiple-ns/)
- [Envoy Gateway chart settings](https://gateway.envoyproxy.io/docs/install/gateway-helm-api/)
- [Cilium L2 limitations](https://docs.cilium.io/en/stable/network/l2-announcements/#limitations)
