---
title: Private access
created: 2026-12-21
tags: [vpn, networking, wireguard]
aliases: [notes/private-access]
---

As in [nixos-lab](https://github.com/4JX/nixos-lab), some services are public, others are available on the LAN and a third group requires a VPN even from home.

The VPN serves as the main entry point for the cluster's admin interfaces. WireGuard alone would have been enough to reach them, but the idea was for users to sign in through [Authelia](20261221-auth-and-sso.md#authelia) and manage their own devices.

## NetBird

[NetBird](https://netbird.io/) is a platform for building private networks with WireGuard. Services on devices without a NetBird client are accessible through a routing peer.

NetBird was the first option considered. It covered most of the requirements, though the initial setup was awkward.

With the [setup key](https://docs.netbird.io/get-started) approach, the management server has to be running before you can generate a key for the routing peer's container. That leaves a manual step halfway through bootstrapping the cluster.

The [Kubernetes operator](https://docs.netbird.io/use-cases/kubernetes) had two ways of exposing services that looked interesting.

- A [`NetworkRouter`](https://docs.netbird.io/use-cases/kubernetes/routing-peer) sets up the routing peer and a `NetworkResource` exposes a Service through it. The catch is that the DNS zone referenced by the router has to exist in NetBird beforehand. The [API](https://docs.netbird.io/api/resources/dns-zones) allows creating it outside the dashboard, though that's still another step outside the operator.
- The [Gateway API integration](https://docs.netbird.io/use-cases/kubernetes/gateway-api) looked like a closer fit given the cluster already uses Envoy Gateway.
  - The operator [hardcodes two GatewayClass names](https://github.com/netbirdio/kubernetes-operator/blob/f1afd5b1e5254782f9ed25845f104b8d956a6e19/internal/controller/gatewayclass_controller.go#L48-L50), `netbird-public` and `netbird-private`. Both route handlers [check which controller owns the gateway](https://github.com/netbirdio/kubernetes-operator/blob/f1afd5b1e5254782f9ed25845f104b8d956a6e19/internal/gatewayutil/gatewayutil.go#L19-L38), but neither distinguishes between the two class names.
  - A [`TCPRoute`](https://github.com/netbirdio/kubernetes-operator/blob/f1afd5b1e5254782f9ed25845f104b8d956a6e19/internal/controller/tcproute_controller.go#L47-L107) creates a network resource for each backend Service with access restricted by NetBird policies. An [`HTTPRoute`](https://github.com/netbirdio/kubernetes-operator/blob/f1afd5b1e5254782f9ed25845f104b8d956a6e19/internal/controller/httproute_controller.go#L166-L186) creates the same resources and also registers a service on NetBird's [reverse proxy](https://docs.netbird.io/manage/reverse-proxy) for each hostname, even on `netbird-private`.

> [!warning]
> The operator doesn't set up authentication for these hostnames, so a public proxy could expose them to the internet. A janky workaround in a self-hosted setup would be to not set up a reverse proxy at all to avoid the risk. These concerns rule out using `HTTPRoute`s for private access through NetBird.

NetBird's proxy has a [NetBird-only mode](https://docs.netbird.io/manage/reverse-proxy/authentication) that limits access to specific groups. The operator would need to enable it for `netbird-private` routes. The proxy cluster also needs to support the `Private` capability. That means a self-hosted `netbird-proxy` or a peer running one, since the shared cloud clusters don't offer it.

Running the proxy in the cluster without the operator also works, as in [loic-roux-404/plateforme](https://github.com/loic-roux-404/plateforme/blob/0d2fc56edacc68e0faabd645fab721f001cc5e59/docs/5-mesh-access.md) and [LuukBlankenstijn/infra](https://github.com/LuukBlankenstijn/infra/blob/eccbb455a0b68ecf30606a348f9a3853db6eb024/docs/cluster/reverse-proxy.md), though the proxy token and services are then created through the API rather than from manifests.

The main advantage over the current setup is being able to give different groups access to different services. The downside is that the proxy would send traffic straight to the Services meaning Envoy Gateway's route matching, filters and security policies would no longer apply to those routes. It would also be one more component to manually run.

## Tailscale and Headscale

[Tailscale](../docs/tailscale-headscale.md) also uses WireGuard to connect devices. Headscale is a self-hosted implementation of its control server that works with the same clients.

Of the options considered, Tailscale looked like the least work once set up. The Kubernetes operator handles exposing services to the network using [grants](https://tailscale.com/docs/features/access-control/grants) and other methods to define which users and devices can reach them. The main reservations were the [limits of the hosted plans](https://tailscale.com/pricing) and a lack of familiarity with Tailscale itself.

Headscale was particularly appealing for keeping the control server in the lab, though support for the Tailscale operator was still missing at the time.

> [!info] Revisiting Headscale
> As of writing this [Headscale 0.30.0-alpha.1](https://github.com/juanfont/headscale/releases/tag/v0.30.0-alpha.1) added support for running the Tailscale operator unmodified. [Testing it on this cluster](../docs/tailscale-headscale.md#on-kubernetes) is still pending, but this is probably the best fit long term.

## WireGuard and WireGuard Portal

[WireGuard Portal](https://wgportal.org/) manages WireGuard interfaces and peers and provides a web UI for users to register their own devices.

The current setup uses plain WireGuard with WireGuard Portal in place of [wg-easy in nixos-lab](https://github.com/4JX/nixos-lab/tree/570dcd64a730a8e60f9d65d9185e19f207b4acbc/home-server/containers/wg-easy). Most of the portal configuration is in a single [YAML file](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/vpn/wg-portal/app/config/config.yaml), including the OIDC integration with Authelia.

Since the portal is only accessible over the VPN, the first device needs a working tunnel before anyone can sign in. A [bootstrap script](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/vpn/wg-portal/app/config/bootstrap.sh) creates `wg0` and the first peer through the portal's API when the pod starts.

DNS for VPN peers is available at `10.44.0.1` via [`k8s_gateway`](https://github.com/k8s-gateway/k8s_gateway), a sidecar in the WireGuard Portal pod. For example, `vpn.i.${CLUSTER_DOMAIN}` resolves to the ClusterIP of `envoy-vpn`. The portal's `HTTPRoute` maps that hostname to its Kubernetes Service.

[The firewall rules and Cilium policy](https://github.com/4JX/home-ops/tree/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/vpn/wg-portal#readme) limit peers to DNS on the tunnel interface and HTTPS through `envoy-vpn`. Access to the portal depends on LLDAP group membership via Authelia, but all peers have the same network access. Giving different groups access to different services over the VPN is where something like Tailscale would come in handy.
