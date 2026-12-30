{self, ...}: {
  flake.nixosModules.nuc8i3beh = {
    pkgs,
    lib,
    ...
  }: {
    imports = with self.nixosModules; [
      nuc8i3behHardware
      nuc8i3behNetworking
      nuc8i3behServices
      common
      backups
      stylix
    ];

    my = {
      boot.secureboot.enable = true;
      disko = {
        enable = true;
        encryption = false;
        device = "/dev/disk/by-id/nvme-nvme.c0a9-323130324534453441333533-435431303030503253534438-00000001";
      };
      impermanence = {
        enable = true;
        machine-id = "dde9c33d829d4e9db48682b3ea731cf9\n";
      };
      nas-mounts = {
        qbittorrent-mount.enable = false;
        media-mount.enable = true;
        nas-address = "11.0.0.1";
        seagate-mount = {
          device = "/dev/disk/by-uuid/6dfd6638-e78b-4913-8bd9-60940e152bfe";
          fsType = "ext4";
          options = ["x-systemd.automount" "noauto" "x-systemd.idle-timeout=60"];
        };
      };
      telegramNotify = {
        enable = true;
        notifyUnits = ["nixos-upgrade" "restic-backups-nas"];
      };
      vars = {
        timeZone = "Europe/Madrid";
        wallpaper = "astronaut.png";
        dockerVolumes = "/opt/docker-services";
        mainInterface = "eno1";
        libva_driver = "iHD";
      };
    };

    hardware = {
      bluetooth.powerOnBoot = true;
      bluetooth.enable = true;
      graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver # For Broadwell (2014) or newer processors. LIBVA_DRIVER_NAME=iHD
          libva-vdpau-driver # Previously vaapiVdpau
          intel-compute-runtime-legacy1
          # intel-ocl # OpenCL support
        ];
      };
    };

    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
      bluez
      intel-gpu-tools
      tpm2-tss
      powertop
      sbctl
    ];

    fileSystems."/mnt/Qbittorrent" = {
      device = "/opt/docker-services/qbittorrent/data/downloads";
      fsType = "btrfs";
      options = ["bind"];
    };

    # List services that you want to enable:
    # Tell Xorg to use the nvidia driver
    services = {
      thermald.enable = true;
      tailscale.useRoutingFeatures = lib.mkForce "both";
      btrfs.autoScrub.enable = true;
      btrfs.autoScrub.interval = "weekly";
      rpcbind.enable = true;
      nfs.server = {
        enable = true;
        exports = ''
          /mnt             *(rw,fsid=0,no_subtree_check)
          /mnt/Qbittorrent *(rw,nohide,insecure,no_root_squash,no_subtree_check)
          /mnt/Seagate *(rw,nohide,insecure,no_root_squash,no_subtree_check)
        '';
      };
      udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="pci", DRIVER=="pcieport", ATTR{power/wakeup}="disabled"
      '';

      avahi = {
        enable = true;
        nssmdns4 = false;
        nssmdns6 = true;
        settings = {
          server = {
            use-ipv4 = false;
            use-ipv6 = true;
            allow-interfaces = [
              "eno1"
              "podman0"
            ];
          };
          publish = {
            disable-publishing = false;
            disable-user-service-publishing = false;
          };
        };
      };
    };

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "25.05"; # Did you read the comment?
  };
}
