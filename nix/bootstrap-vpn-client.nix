# Bootstrap WireGuard peer, for reaching *.i. routes before users exist
# Its public key is the peer in kubernetes/apps/vpn/wg-portal/app/config/bootstrap.sh
# Needs sops-nix on the importing host
{ config, lib, ... }:
{
  options.local.home-ops.bootstrap-vpn-client.enable =
    lib.mkEnableOption "the home-ops bootstrap VPN client";

  config = lib.mkIf config.local.home-ops.bootstrap-vpn-client.enable {
    sops.secrets.wg-bootstrap-tilde = {
      format = "binary";
      sopsFile = ../bootstrap/wireguard/tilde.conf;
    };

    sops.secrets.wg-bootstrap-tilde-lan = {
      format = "binary";
      sopsFile = ../bootstrap/wireguard/tilde-lan.conf;
    };

    networking.wg-quick.interfaces.bootstrap-tilde = {
      autostart = false;
      configFile = config.sops.secrets.wg-bootstrap-tilde.path;
    };

    networking.wg-quick.interfaces.bootstrap-tilde-lan = {
      autostart = false;
      configFile = config.sops.secrets.wg-bootstrap-tilde-lan.path;
    };

    # Both profiles use the same peer address and routes.
    systemd.services.wg-quick-bootstrap-tilde-lan = {
      conflicts = [ "wg-quick-bootstrap-tilde.service" ];
      after = [ "wg-quick-bootstrap-tilde.service" ];
    };
  };
}
