{ config, lib, ... }:
{
  config = lib.mkIf config.local.home-ops.enable {
    # For wg0 in the wg-portal pod
    boot.kernelModules = [ "wireguard" ];

    # Lets the wg-portal pod forward peer traffic
    services.k3s.extraFlags = [ "--kubelet-arg=allowed-unsafe-sysctls=net.ipv4.ip_forward" ];
  };
}
