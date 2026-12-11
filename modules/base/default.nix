{
  config,
  pkgs,
  username,
  lib,
  inputs,
  ...
}: {
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.package = inputs.nixpkgs-small.legacyPackages.${pkgs.stdenv.hostPlatform.system}.nix;
  nix.settings.allowed-users = ["@wheel"];

  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  hardware.enableAllFirmware = true;

  boot.blacklistedKernelModules = [
    # Fixes logitech scrollwheel when wireless
    "hid_logitech_dj"
    "hid_logitech_hidpp"
    # Disable binds to acpi-button that sends SIGRTMIN+4 (poweroff)
    "tiny_power_button"
  ];

  time.timeZone = "Europe/Copenhagen";
  i18n.defaultLocale = "en_US.UTF-8";
  nixpkgs.config.allowUnfree = true;

  # Networking
  services.resolved.enable = true;
  ## Remove fallbackDNS
  imports = [
    (
      if (lib.versionOlder lib.version "26.05")
      then {
        services.resolved.extraConfig = ''
          FallbackDNS=
        '';
      }
      else {
        services.resolved.settings.Resolve = {
          FallbackDNS = "";
        };
      }
    )
  ];

  networking = {
    networkmanager.enable = true;
    nameservers = [
      "1.1.1.2"
      "1.0.0.2"
    ];
    dhcpcd.extraConfig = "nohook resolv.conf";
  };
  systemd.services.NetworkManager-wait-online.enable = false;
  users.users.${username}.extraGroups = ["networkmanager"];

  # Firewall
  networking.firewall = {
    enable = true;
    allowPing = false;
  };

  # Firmware Updater
  services.fwupd.enable = true;

  # inotify
  boot.kernel.sysctl = {
    "fs.inotify.max_user_watches" = "524288";
    "fs.inotify.max_user_instances" = "524288";
  };

  # Base packages
  environment.systemPackages = with pkgs; [
    zip
    unzip
    btop
    spice-vdagent
  ];

  programs.nix-index-database.comma.enable = true;

  # Remove sudo lectures
  security.sudo.extraConfig = ''
    # rollback results in sudo lectures after each reboot
    Defaults lecture = never
  '';

  # Thermal Management
  services.thermald.enable = true;

  # Increase amount of files we can have open
  security.pam.loginLimits = [
    {
      domain = "*";
      type = "soft";
      item = "nofile";
      value = "16384";
    }
  ];

  security.polkit.enable = true;

  # Configure Disko VM
  services.spice-vdagentd.enable = true;
  services.qemuGuest.enable = true;
  virtualisation.vmVariantWithDisko = {
    virtualisation = {
      cores = 8;
      memorySize = 8096;
      qemu.options = [
        "-enable-kvm"
        "-device"
        "virtio-gpu-gl"
        "-display"
        "spice-app,gl=on"
        "-vga"
        "none"
        "-cpu"
        "host"
        "-mem-prealloc"
        "-spice"
        "unix=on,ipv4=off,ipv6=off,disable-ticketing=on"
      ];
      writableStoreUseTmpfs = false;

      fileSystems."/var/log".neededForBoot = true;
      fileSystems."/swap".neededForBoot = true;

      # Mount local .ssh directory, so the secrets can be decrypted.
      sharedDirectories."secrets_decryption_key" = {
        source = "/home/$USER/.ssh";
        target = dirOf (builtins.head config.age.identityPaths);
      };
    };

    # Add dummy cryptkey for VM
    disko.devices.disk.cryptkey = {
      type = "disk";
      content.type = "gpt";

      content.partitions.cryptkey = {
        size = "4096";
        label = "CRYPTKEY";

        content = {
          type = "filesystem";
          format = "vfat";
        };
      };
    };
  };

  # Garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Nix Settings
  nix.settings = {
    auto-optimise-store = true;
    builders-use-substitutes = true;
    substituters = [
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    experimental-features = ["nix-command" "flakes"];
  };
}
