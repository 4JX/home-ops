# Cilium

Cilium provides pod networking, kube-proxy replacement, and LAN LoadBalancer
IP announcements. The configuration uses Cilium's default VXLAN tunnel mode.
K3s allocates pod addresses from `10.42.0.0/16`, defined in `nix/k3s.nix`, and
Cilium consumes the node PodCIDRs through Kubernetes IPAM. The LAN address
`192.168.1.120` is available for the Envoy Gateway service.

With one node, local pod traffic stays on the host. VXLAN carries pod traffic
between nodes if more are added; the node network must then allow UDP/8472.

## Documentation

- [Cilium documentation](https://docs.cilium.io/en/stable/)
- [Kubernetes without kube-proxy](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/)
- [Routing modes](https://docs.cilium.io/en/stable/network/concepts/routing/)
- [LoadBalancer IP Address Management](https://docs.cilium.io/en/stable/network/lb-ipam/)
- [L2 announcements](https://docs.cilium.io/en/stable/network/l2-announcements/)
