# Envoy Gateway

**Project** · [Docs](https://gateway.envoyproxy.io/docs/) · [GitHub](https://github.com/envoyproxy/gateway)<br>
**API reference** · [kubespec](https://kubespec.dev/envoy-gateway) · [CRDpedia](https://crdpedia.dev/projects/envoy-gateway/)

Envoy Gateway provides the shared entry point for application traffic using
Kubernetes Gateway API.

**Helm** · [Chart configuration](https://gateway.envoyproxy.io/docs/install/gateway-helm-api/)

## Routing & TLS

[Gateway configuration](gateway/) holds shared proxy and TLS settings, while
application routes stay alongside their workloads. This separates common entry
points from individual services, with certificate issuance and renewal handled
by [cert-manager](../../cert-manager/cert-manager/).

**Reference** · [Gateway API docs](https://gateway-api.sigs.k8s.io/) · [HTTP routing](https://gateway.envoyproxy.io/docs/tasks/traffic/http-routing/) · [Routes across namespaces](https://gateway-api.sigs.k8s.io/guides/multiple-ns/) · [TLS](https://gateway-api.sigs.k8s.io/guides/tls/)

**Gateway API reference** · [kubespec](https://kubespec.dev/gateway-api) · [Upstream](https://gateway-api.sigs.k8s.io/reference/spec/)
