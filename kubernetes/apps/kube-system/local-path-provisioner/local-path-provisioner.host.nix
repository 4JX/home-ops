{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # Flux manages the replacement provisioner
    services.k3s.disable = [ "local-storage" ];

    # Require the host-defined config mount before starting k3s
    systemd.services.k3s.unitConfig.RequiresMountsFor = [ "/containers/config" ];

    # Must match nodePathMap in app/helmrelease.yaml
    systemd.tmpfiles.rules = [
      "d /containers/config/kubernetes 0755 root root -"
    ];
  };
}
