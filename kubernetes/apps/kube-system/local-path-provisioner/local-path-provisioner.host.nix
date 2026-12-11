{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # Flux manages the replacement provisioner
    services.k3s.disable = [ "local-storage" ];

    # Avoid writing volume data into the root filesystem when the SSD is absent
    systemd.services.k3s.unitConfig.RequiresMountsFor = [ "/containers/config" ];

    # Must match nodePathMap in app/helmrelease.yaml
    systemd.tmpfiles.rules = [
      "d /containers/config/kubernetes 0755 root root -"
    ];
  };
}
