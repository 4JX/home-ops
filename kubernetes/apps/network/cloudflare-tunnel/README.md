# Cloudflare Tunnel

**Project** · [Docs](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/) · [GitHub](https://github.com/cloudflare/cloudflared)

Cloudflared provides public access to cluster services through an outbound
connection to Cloudflare, with [Envoy Gateway](../envoy-gateway/) handling
application routing and HTTPS inside the cluster.

## Routing & DNS

Tunnel ingress rules are defined in the [workload's ConfigMap](app/helmrelease.yaml)
and mounted at `/etc/cloudflared/config.yaml`.
[ExternalDNS](../external-dns/) publishes the tunnel hostname and application
records. Requests pass through to Envoy over HTTPS, preserving the application's
Host header for routing. Origin certificates come from
[cert-manager](../../cert-manager/cert-manager/).

**Reference** · [Locally managed tunnels](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/do-more-with-tunnels/local-management/) · [Origin parameters](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/configure-tunnels/cloudflared-parameters/origin-parameters/)
