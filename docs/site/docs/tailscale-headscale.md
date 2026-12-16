---
title: Tailscale/Headscale
tags: [vpn, networking]
---

## Tailscale

[Tailscale](https://tailscale.com/docs) connects devices over a private WireGuard network called a tailnet. A control server coordinates device registration, distributes public keys and shares access rules with clients.

## Headscale

[Headscale](https://headscale.net/stable/) is an open source, self-hosted implementation of the Tailscale control server. Devices still run the Tailscale client and register with the Headscale server.

## On Kubernetes

The Tailscale [Kubernetes Operator](https://tailscale.com/docs/kubernetes-operator) can expose cluster services to a tailnet and give workloads access to services on the tailnet.

Headscale closed its [tracking issue for the operator](https://github.com/juanfont/headscale/issues/3086) as completed. The [changelog for the unreleased 0.30.0](https://github.com/juanfont/headscale/blob/99c9df188db256850b012128c6851dd07f5eea71/CHANGELOG.md#oauth-clients-and-scopes-for-the-v2-api) says the operator can use Headscale without modification now that the v2 API supports OAuth 2.0 client credentials. [Testing it on this cluster](../todo.md#security) is still pending.
