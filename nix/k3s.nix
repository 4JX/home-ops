{ cliPackages }:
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
    # This kubeconfig grants cluster-admin access; list trusted users only
    users.groups = {
      "${cfg.kubeconfigGroup}".members = cfg.kubeconfigUsers;
    };

    services.k3s = {
      enable = true;
      role = "server";

      gracefulNodeShutdown.enable = true;

      extraFlags = [
        "--cluster-cidr=${cfg.podCIDR}"
        # Encrypt Secrets at rest; API access still permits reading them
        "--secrets-encryption"
        # Keep the admin kubeconfig root-owned while sharing group read access
        "--write-kubeconfig-mode=0640"
        "--write-kubeconfig-group=${cfg.kubeconfigGroup}"
      ];
    };

    environment.variables.KUBECONFIG = kubeconfig;
    environment.shellAliases.k = "kubectl";

    environment.systemPackages =

      (with pkgs; [
        k3s
        fluxcd
      ])
      ++ cliPackages pkgs;

    networking = {
      nftables.enable = true;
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

    warnings = [
      ''
        home-ops: TCP/6443 is currently open on every host interface; restrict it
        to the management interface when the final machine's interface is known.
      ''
    ];
  };
}
