{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.local.home-ops.enable {
    services.k3s = {
      # Cilium IPAM and L2 announcements replace the bundled ServiceLB
      disable = [ "servicelb" ];
      extraFlags = [
        # Cilium supplies pod networking and network policy enforcement
        "--flannel-backend=none"
        "--disable-network-policy"
        # Must match kubeProxyReplacement: true in app/helmrelease.yaml
        "--disable-kube-proxy"
      ];
    };

    environment.systemPackages = [ pkgs.cilium-cli ];

    networking.firewall.extraReversePathFilterRules = ''
      # Cilium host devices can receive traffic whose return route differs
      iifname { "cilium_host", "cilium_net" } accept
      # Cilium endpoint veth names use lxc*; restrict this exception to pod sources
      iifname "lxc*" ip saddr ${config.local.home-ops.podCIDR} accept
    '';
  };
}
