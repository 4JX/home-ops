{ config, lib, ... }:
{
  options.local.home-ops.ddns.enable = lib.mkEnableOption "Cloudflare dynamic DNS";

  config = lib.mkIf config.local.home-ops.ddns.enable {
    # https://github.com/Mic92/sops-nix#restartingreloading-systemd-units-on-secret-change
    sops.secrets.cloudflare-ddns-env = {
      sopsFile = ./secret.sops.yaml;
      restartUnits = [ "cloudflare-ddns.service" ];
    };

    # https://search.nixos.org/options?channel=unstable&query=services.cloudflare-ddns
    # https://github.com/favonia/cloudflare-ddns/blob/v1.18.0/README.markdown
    services.cloudflare-ddns = {
      enable = true;
      credentialsFile = config.sops.secrets.cloudflare-ddns-env.path;
      # Supplied by credentialsFile
      ip4Domains = [ ];
      # Uses these endpoints
      # https://api.cloudflare.com/cdn-cgi/trace
      # https://www.cloudflare.com/cdn-cgi/trace
      # https://connectivity.cloudflareclient.com/cdn-cgi/trace
      provider.ipv4 = "cloudflare.trace";
      provider.ipv6 = "none";
      # Already the default, but done explicitly
      updateCron = "@every 5m";
      proxied = "false";
    };

    # https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html#Sandboxing
    systemd.services.cloudflare-ddns.serviceConfig = {
      CapabilityBoundingSet = "";
      LockPersonality = true;
      MemoryDenyWriteExecute = true;
      ProtectClock = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      SystemCallArchitectures = "native";
      UMask = "0077";
    };
  };
}
