# Podinfo

**Project** · [Docs](https://github.com/stefanprodan/podinfo#readme) · [GitHub](https://github.com/stefanprodan/podinfo)

Dummy pod to check DNS publication, certificate issuance, and routing through
[Envoy Gateway](../../network/envoy-gateway/).

Its [HTTPRoutes](app/httproute.yaml) attach to the shared gateway and, as
`podinfo.i.${CLUSTER_DOMAIN}`, to the private one reached over [WireGuard](../../vpn/wg-portal/).

**Reference** · [Podinfo chart](https://github.com/stefanprodan/podinfo/tree/master/charts/podinfo) · [Gateway API routing](https://gateway-api.sigs.k8s.io/guides/http-routing/)
