# https://github.com/nix-community/disko/blob/master/example/zfs.nix
{
  disko.devices = {
    # Standalone data disk
    disk.kingston = {
      type = "disk";
      device = "/dev/disk/by-id/ata-KINGSTON_SV300S37A120G_50026B767101AF40";
      content = {
        type = "zfs";
        pool = "k8s";
      };
    };

    zpool.k8s = {
      type = "zpool";
      # Commented values are OpenZFS 2.4.5 defaults on Linux
      options = {
        # Sector alignment and SSD TRIM
        ashift = "12";
        # autotrim = "off";

        # Device expansion and replacement
        # autoexpand = "off";
        # autoreplace = "off";

        # Protection against simultaneous imports on multiple hosts
        # multihost = "off";
      };

      rootFsOptions = {
        mountpoint = "none";

        # Record size and space efficiency
        # recordsize = "128K";
        # compression = "off";
        # dedup = "off";

        # File access timestamps
        # atime = "on";
        # relatime = "on";

        # Access control lists and extended attributes
        # Extended ACL support stored efficiently
        acltype = "posixacl";
        xattr = "sa";

        # Encryption at rest
        # encryption = "off";
      };
    };
  };
}
