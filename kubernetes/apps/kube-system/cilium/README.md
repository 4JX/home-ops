# Cilium

Cilium provides pod networking and eBPF Service forwarding in place of k3s'
Flannel and kube-proxy. K3s allocates node PodCIDRs from `10.42.0.0/16`, defined
in [the host module](../../../../nix/k3s.nix); Cilium's Kubernetes IPAM uses
those allocations. The agent reaches the API at `127.0.0.1:6443`, avoiding a
ClusterIP dependency while it brings up Service networking on `luna`.

Routing uses the chart's default VXLAN mode. On the single node, local pod
traffic stays on the host. Hubble observability and Cilium's Envoy L7 proxy are
disabled; HTTP routing is handled by the separate Envoy Gateway installation.

`config/lb-pool.yaml` makes `192.168.1.120` available to LoadBalancer Services.
Reserve it outside the router's DHCP pool. Allocating an address and advertising
it are separate functions: `config/l2-announcement-policy.yaml` enables ARP
responses so LAN clients can reach allocated addresses. The policy has no
Service selector, so it applies to all eligible LoadBalancer Services. The pool
contains only one address.

The Envoy Service uses `externalTrafficPolicy: Cluster` because Cilium's L2
announcements do not support `Local` forwarding.

## Documentation

- [Helm values](https://docs.cilium.io/en/stable/helm-reference/)
- [Kubernetes without kube-proxy](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/)
- [Routing modes](https://docs.cilium.io/en/stable/network/concepts/routing/)
- [LoadBalancer IP Address Management](https://docs.cilium.io/en/stable/network/lb-ipam/)
- [L2 announcements and limitations](https://docs.cilium.io/en/stable/network/l2-announcements/)
