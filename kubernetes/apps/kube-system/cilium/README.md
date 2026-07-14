<!-- markdownlint-disable MD033 -->

# Cilium

**Project** · [Docs](https://docs.cilium.io/en/stable/) · [GitHub](https://github.com/cilium/cilium)<br>
**API reference** · [kubespec](https://kubespec.dev/cilium) · [doc.crds.dev](https://doc.crds.dev/github.com/cilium/cilium) · [CRDpedia](https://crdpedia.dev/projects/cilium/)

Cilium provides pod networking and eBPF Service forwarding, replacing k3s'
Flannel and kube-proxy.

## Host networking

The [Cilium release](app/helmrelease.yaml) uses Kubernetes IPAM with the node
PodCIDRs allocated by [k3s](../../../../nix/k3s.nix). API access uses the host
endpoint directly. HTTP routing is handled by
[Envoy Gateway](../../network/envoy-gateway/).

**Reference** · [Helm values](https://docs.cilium.io/en/stable/helm-reference/) · [Kube-proxy replacement](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/) · [Routing](https://docs.cilium.io/en/stable/network/concepts/routing/)

## LoadBalancer services

The [address pool](config/lb-pool.yaml) allocates LAN addresses to LoadBalancer
Services; the [L2 policy](config/l2-announcement-policy.yaml) advertises them to
LAN clients. Pool addresses must stay outside the router's DHCP range.
L2 announcements require cluster-wide Service forwarding.

**Reference** · [LoadBalancer IPAM](https://docs.cilium.io/en/stable/network/lb-ipam/) · [L2 announcements](https://docs.cilium.io/en/stable/network/l2-announcements/)
