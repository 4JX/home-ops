# Bootstrap WireGuard peer, for reaching *.i. routes before users exist
# Its public key is the peer in kubernetes/apps/vpn/wg-portal/app/config/bootstrap.sh
# Needs sops-nix on the importing host
{ config, lib, ... }:
{
  options.local.home-ops.vpn-client.enable = lib.mkEnableOption "the home-ops bootstrap VPN client";

  config = lib.mkIf config.local.home-ops.vpn-client.enable {
    sops.secrets.wg-tilde = {
      format = "binary";
      sopsFile = ../bootstrap/wireguard/tilde.conf;
    };

    networking.wg-quick.interfaces.tilde = {
      autostart = false;
      configFile = config.sops.secrets.wg-tilde.path;
    };
  };
}
