{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.local.home-ops;
  # Shared by k3s address allocation and the host firewall pod-source rules.
  podCIDR = "10.42.0.0/16";
  kubeconfig = "/etc/rancher/k3s/k3s.yaml";
  bootstrap = pkgs.callPackage ./bootstrap.nix { };
in
{
  options.local.home-ops = {
    enable = lib.mkEnableOption "home-ops k3s integration";

    kubeconfigUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Users granted read access to the k3s admin kubeconfig.";
    };

    kubeconfigGroup = lib.mkOption {
      type = lib.types.str;
      default = "k3s";
      description = "Group granted read access to the k3s admin kubeconfig.";
    };
  };

  config = lib.mkIf cfg.enable {
    # This kubeconfig grants cluster-admin access; list trusted users only.
    users.groups = {
      "${cfg.kubeconfigGroup}".members = cfg.kubeconfigUsers;
    };

    services.k3s = {
      enable = true;
      role = "server";

      gracefulNodeShutdown.enable = true;

      # Cilium, Envoy Gateway, and Flux-managed storage replace these addons.
      disable = [
        "local-storage"
        "servicelb"
        "traefik"
      ];

      extraFlags = [
        "--cluster-cidr=${podCIDR}"
        # Encrypt Secrets at rest; API access still permits reading them.
        "--secrets-encryption"
        # Disable k3s networking and policy components replaced by Cilium.
        "--flannel-backend=none"
        "--disable-network-policy"
        # Must match kubeProxyReplacement: true in Cilium's HelmRelease.
        "--disable-kube-proxy"
        # Keep the admin kubeconfig root-owned while sharing group read access.
        "--write-kubeconfig-mode=0640"
        "--write-kubeconfig-group=${cfg.kubeconfigGroup}"
      ];
    };

    # Avoid writing volume data into the root filesystem when a drive is absent.
    systemd.services.k3s.unitConfig.RequiresMountsFor = [
      "/containers/config"
      "/containers/mediaserver"
    ];

    # Must match local-path-provisioner's nodePathMap.
    systemd.tmpfiles.rules = [
      "d /containers/config/kubernetes 0755 root root -"
    ];

    environment.variables.KUBECONFIG = kubeconfig;

    environment.systemPackages = with pkgs; [
      k3s
      kubectl
      kubernetes-helm
      cilium-cli
      fluxcd
      bootstrap
      k9s
      age
      jq
      sops
      yq-go
    ];

    networking = {
      nftables.enable = true;
      firewall = {
        checkReversePath = true;
        logReversePathDrops = true;

        allowedTCPPorts = [ 6443 ];

        extraReversePathFilterRules = ''
          # Cilium host devices can receive traffic whose return route differs.
          iifname { "cilium_host", "cilium_net" } accept
          # Endpoint veth names use lxc*; restrict this exception to pod sources.
          iifname "lxc*" ip saddr ${podCIDR} accept
        '';

        extraInputRules = ''
          # Metrics Server runs in a pod and scrapes the kubelet.
          ip saddr ${podCIDR} tcp dport 10250 \
            accept comment "Pods to kubelet for metrics"
        '';
      };
    };

    warnings = [
      ''
        home-ops: TCP/6443 is currently open on every host interface; restrict it
        to the management interface when the final machine's interface is known.
      ''
    ];
  };
}
