# Envoy Gateway and Gateway API

Envoy Gateway is the controller; the `envoy` Gateway creates the proxy Service
and pods that handle application traffic. Its `GatewayClass` selects the
controller and references the `EnvoyProxy` settings for that proxy.

Cilium's single-address LoadBalancer pool supplies `192.168.1.120`. The Gateway
has an HTTP listener on port 80, without TLS termination or an authentication
gate. DNS records and public forwarding are configured outside this directory.

Applications attach HTTPRoutes to `network/envoy`. The listener accepts routes
from all namespaces; a route in another namespace must set its parent's
`namespace: network`. Each route supplies its own hostname and backend Service.

The EnvoyProxy sets `externalTrafficPolicy: Cluster` for compatibility with
Cilium L2 announcements. Helm installs and upgrades the chart's CRDs through
`CreateReplace`; CRD changes therefore accompany chart upgrades.

## Documentation

- [Envoy Gateway HTTP routing](https://gateway.envoyproxy.io/v1.8/tasks/traffic/http-routing/)
- [Gateway API resource model](https://gateway-api.sigs.k8s.io/concepts/api-overview/)
- [Routes across namespaces](https://gateway-api.sigs.k8s.io/guides/multiple-ns/)
- [Envoy Gateway chart settings](https://gateway.envoyproxy.io/docs/install/gateway-helm-api/)
- [Cilium L2 limitations](https://docs.cilium.io/en/stable/network/l2-announcements/#limitations)
