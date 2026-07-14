{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # Require the host-defined media mount before starting k3s
    systemd.services.k3s.unitConfig.RequiresMountsFor = [ "/containers/mediaserver" ];
  };
}
