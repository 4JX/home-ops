{ config, lib, ... }:
let
  cfg = config.local.home-ops;
  pools = lib.mapAttrsToList (_: pool: pool.name) config.disko.devices.zpool;
in
{
  options.local.home-ops = {
    disko.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      defaultText = lib.literalExpression "config.local.home-ops.enable";
      description = "Include the host's Disko layout in NixOS";
    };

    zfs = {
      enable = lib.mkEnableOption "ZFS support even without Disko pools";

      autoImportPools = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Add Disko pools to boot.zfs.extraPools for automatic import at boot";
      };
    };
  };

  config = lib.mkIf (cfg.zfs.enable || pools != [ ]) {
    boot.supportedFilesystems.zfs = true;
    boot.zfs = {
      extraPools = lib.mkIf cfg.zfs.autoImportPools pools;
      # Avoid force importing pools, 26.11 default
      forceImportRoot = false;
    };
  };
}
