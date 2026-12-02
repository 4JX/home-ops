# NixOS and k3s

Enable the exported `nixosModules.home-ops` module with
`local.home-ops.enable = true;`. It runs a single k3s server and installs the
bootstrap tools. The host's `pkgs.k3s` determines the Kubernetes version.

K3s' bundled Flannel, kube-proxy, network-policy controller, Traefik, ServiceLB,
and local-storage provisioner are disabled. [Cilium](../kubernetes/apps/kube-system/cilium/)
provides pod and Service networking, [Envoy Gateway](../kubernetes/apps/network/envoy-gateway/)
handles HTTP routing, and [local-path provisioner](../kubernetes/apps/kube-system/local-path-provisioner/)
creates application volumes. Pods need Cilium installed before they can start normally.

The host must provide `/containers/config` on the SSD and
`/containers/mediaserver` on the HDD. The k3s service requires both paths to be
mounted; the module does not format or mount the drives.

Run `mise run //bootstrap:cluster` from a current repository checkout after
activating the host configuration. Set `SOPS_AGE_KEY_FILE` to the cluster age key
path on the first run. See [bootstrap](../bootstrap/) and
[Flux bootstrap and secrets](../kubernetes/apps/flux-system/).
The task runs the [bootstrap Helmfile](../bootstrap/helmfile/apps.yaml), whose
templates read the checkout's Flux HelmReleases for chart digests and values.
Only Cilium, Flux Operator and Flux Instance are bootstrapped; Flux installs the
remaining controllers and applications through their reconciliation dependencies.

`local.home-ops.kubeconfigUsers` grants access to the cluster-admin kubeconfig,
including permission to read Secrets and change any cluster resource. The
firewall allows API access on TCP/6443 on every interface; kubelet access on
TCP/10250 is allowed from the pod CIDR for Metrics Server.

## Documentation

- [k3s custom CNI configuration](https://docs.k3s.io/networking/basic-network-options#custom-cni)
- [k3s packaged components](https://docs.k3s.io/installation/packaged-components)
- [k3s server options](https://docs.k3s.io/cli/server)
- [NixOS k3s options](https://search.nixos.org/options?channel=unstable&query=services.k3s)
