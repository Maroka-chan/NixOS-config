{
  username,
  lib,
  pkgs,
  inputs,
  config,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/disko/btrfs_luks_impermanence.nix
    ../../modules/hardware/gpu/amd.nix
    ../../modules/development/default.nix
    ./niri.nix
    inputs.nixos-hardware-gpdduo.nixosModules.gpd-duo
  ];

  filesystem.btrfs.enable = true;

  users.mutableUsers = false;
  age.secrets."${username}-password".file = ../../secrets/${username}-password.age;
  users.users.${username} = {
    hashedPasswordFile = config.age.secrets."${username}-password".path;
    extraGroups = ["wireshark" "dialout"];
  };

  nix.settings.trusted-users = ["${username}"];

  environment.systemPackages = with pkgs; [
    ddcutil
  ];

  # Home Manager
  home-manager.users.${username} = {
    imports = [
      ./home.nix
    ];
  };

  configured.programs.firefox.enableLocalExtensions = false;
  configured.programs.firefox.maxSearchResults = 10;

  services = {
    hardware.bolt.enable = true;
    auto-cpufreq = {
      enable = true;
      settings = {
        battery = {
          energy_performance_preference = "power";
          governor = "powersave";
          turbo = "auto";
        };
        charger = {
          energy_performance_preference = "performance";
          governor = "performance";
          turbo = "always";
        };
      };
    };
    upower.enable = true;
    logind.settings.Login.HandleLidSwitch = "suspend";
    # The second screen (DP-3) makes logind consider the laptop always docked
    logind.settings.Login.HandleLidSwitchDocked = "suspend";

    fprintd.enable = true;

    tailscale = {
      enable = true;
      openFirewall = true;
    };

    ollama = {
      enable = true;
      package = pkgs.ollama-rocm;
    };
  };

  systemd.services.tailscaled.wantedBy = lib.mkForce [];
  systemd.services.ollama.wantedBy = lib.mkForce [];

  networking.firewall = {
    allowedTCPPorts = [];
    allowedUDPPorts = [53 67 68];
  };

  # Git
  #programs.git.config.user.signingkey = "6CF9E05D378A01C5";

  ### Programs ###
  # VPN
  configured.programs.mullvad.enable = true;
  # Games
  programs.steam.enable = true;

  # Utils
  programs.cnping.enable = true;
  programs.kdeconnect.enable = true;

  # Editors
  programs.neovim-monica = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
    usbmon.enable = true;
    dumpcap.enable = true;
  };

  programs.ghidra = {
    enable = false;
    gdb = true;
    package = pkgs.ghidra.withExtensions (p: with p; [ghidra-firmware-utils lightkeeper machinelearning gnudisassembler kaiju findcrypt ret-sync]);
  };

  configured.programs.vscodium = {
    enable = true;
  };

  services.udev.extraRules = ''
    # Expose the second screen (DP-3) as a backlight device, ddcci is not auto-detected since Linux 6.8
    ACTION=="add", SUBSYSTEM=="i2c", KERNEL=="i2c-[0-9]*", KERNELS=="card[0-9]*-DP-3", ATTR{new_device}="ddcci 0x37"

    # Jetson
    SUBSYSTEM=="usb", ATTR{idVendor}=="0955", ATTR{idProduct}=="7c18", MODE="0666"
  '';

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.05";
}
