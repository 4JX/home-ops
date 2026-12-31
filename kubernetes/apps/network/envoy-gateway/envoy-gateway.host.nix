{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # Envoy Gateway handles routing and its chart supplies the Gateway API CRDs
    # K3s 1.37+ bundles those CRDs separately from Traefik
    # https://docs.k3s.io/networking/networking-services#gateway-api
    services.k3s.disable = [
      "traefik"
      "gateway-api-crd"
    ];
  };
}
