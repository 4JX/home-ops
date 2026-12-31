# Podinfo

**Project** · [Docs](https://github.com/stefanprodan/podinfo#readme) · [GitHub](https://github.com/stefanprodan/podinfo)

Pod used to check (private) DNS, TLS and [Envoy Gateway](../../network/envoy-gateway/)
routing. Served through [`podinfo.i.${CLUSTER_DOMAIN}`](app/httproute.yaml) via [WireGuard](../../vpn/wg-portal/).

Also used to test Envoy client recognition via the [headers endpoint](https://github.com/stefanprodan/podinfo/blob/7.0.0/docs/api.md) with the `Envoy-Client-IP` and `Envoy-Peer-IP` values set by the route.

**Reference** · [Podinfo chart](https://github.com/stefanprodan/podinfo/tree/master/charts/podinfo) · [Gateway API routing](https://gateway-api.sigs.k8s.io/guides/http-routing/)
