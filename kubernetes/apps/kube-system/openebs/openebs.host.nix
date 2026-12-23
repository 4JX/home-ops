{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # OpenEBS replaces the local-path provisioner bundled with k3s
    services.k3s.disable = [ "local-storage" ];
  };
}
