{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # Avoid writing volume data into the root filesystem when the HDD is absent
    systemd.services.k3s.unitConfig.RequiresMountsFor = [ "/containers/mediaserver" ];
  };
}
