{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # Envoy Gateway provides HTTP routing instead of the bundled Traefik
    services.k3s.disable = [ "traefik" ];
  };
}
