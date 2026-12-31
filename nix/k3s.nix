{ kubePackages }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.local.home-ops;
  kubeconfig = "/etc/rancher/k3s/k3s.yaml";
in
{
  options.local.home-ops = {
    enable = lib.mkEnableOption "home-ops k3s integration";

    podCIDR = lib.mkOption {
      type = lib.types.str;
      default = "10.42.0.0/16";
      description = "Pod CIDR shared by k3s address allocation and host firewall rules.";
    };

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
    # Grant users cluster admin access
    users.groups = {
      "${cfg.kubeconfigGroup}".members = cfg.kubeconfigUsers;
    };

    services.k3s = {
      enable = true;
      role = "server";
      package = pkgs.k3s_1_37;

      gracefulNodeShutdown.enable = true;

      extraFlags = [
        "--cluster-cidr=${cfg.podCIDR}"
        # Encrypt Secrets at rest
        "--secrets-encryption"
        # Allow for the cluster group to read the config
        "--write-kubeconfig-mode=0640"
        "--write-kubeconfig-group=${cfg.kubeconfigGroup}"
      ];
    };

    environment.variables.KUBECONFIG = kubeconfig;
    environment.shellAliases.k = "kubectl";

    environment.systemPackages =
      (with pkgs; [
        config.services.k3s.package
        fluxcd
      ])
      ++ kubePackages;

    networking = {
      nftables = {
        enable = true;
        # Preserve Cilium's host identity marks for kubelet probes on firewall reload.
        # NixOS defaults to a full flush for state versions before 23.11
        # https://github.com/NixOS/nixpkgs/blob/a349d4b3ce421fa2a68b233bf13609665ebf0884/nixos/modules/services/networking/nftables.nix#L280-L283
        flushRuleset = false;
      };
      firewall = {
        checkReversePath = true;
        logReversePathDrops = true;

        allowedTCPPorts = [ 6443 ];

        extraInputRules = ''
          # Metrics Server runs in a pod and scrapes the kubelet
          ip saddr ${cfg.podCIDR} tcp dport 10250 \
            accept comment "Pods to kubelet for metrics"
        '';
      };
    };
  };
}
