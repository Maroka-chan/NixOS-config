# Segger J-Link host tools + udev rules for user access to the probes.
{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  module_name = "segger";
  cfg = config.configured.development."${module_name}";
  inherit (lib) mkEnableOption mkIf;
  unstable-pkgs = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
    config.segger-jlink.acceptLicense = true;
  };

  # FIXME: curl 8.23.0 rejects the resume flag that the fetchurl builder
  # always adds when the request also sends POST data, which segger-jlink
  # needs to accept the licence (https://github.com/NixOS/nixpkgs/issues/580434).
  # Fetch without resume. Name and hash match fetchurl, so the store path is
  # unchanged. Remove when the issue is fixed.
  segger-jlink-headless = unstable-pkgs.segger-jlink-headless.override {
    fetchurl = {
      url,
      hash,
      curlOpts ? "",
    }:
      unstable-pkgs.stdenvNoCC.mkDerivation {
        name = baseNameOf url;
        nativeBuildInputs = [unstable-pkgs.curl];
        SSL_CERT_FILE = "${unstable-pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
        impureEnvVars = lib.fetchers.proxyImpureEnvVars;
        outputHashMode = "flat";
        outputHash = hash;
        buildCommand = ''
          curl --fail --location --retry 3 ${curlOpts} \
            --output "$out" ${lib.escapeShellArg url}
        '';
      };
  };
  # END OF FIX
in {
  options.configured.development."${module_name}" = {
    enable = mkEnableOption "Enable Segger J-Link tools and probe udev rules";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [
      segger-jlink-headless
    ];

    services.udev.extraRules = ''
      # --- BEGIN 99-jlink.rules ---
      ACTION!="add", SUBSYSTEM!="usb_device", GOTO="jlink_rules_end"
      #
      ATTR{idProduct}=="0101", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="0102", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="0103", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="0104", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="0105", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="0107", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="0108", ATTR{idVendor}=="1366", MODE="666"
      #
      ATTR{idProduct}=="0101", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0102", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0103", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0104", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0105", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0107", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0108", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      #
      ATTR{idProduct}=="1001", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1002", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1003", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1004", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1005", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1006", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1007", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1008", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1009", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="100a", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="100b", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="100c", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="100d", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="100e", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="100f", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1010", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1011", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1012", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1013", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1014", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1015", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1016", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1017", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1018", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1019", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="101a", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="101b", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="101c", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="101d", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="101e", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="101f", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1020", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1021", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1022", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1023", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1024", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1025", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1026", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1027", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1028", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1029", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="102a", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="102b", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="102c", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="102d", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="102e", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="102f", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1050", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1051", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1052", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1053", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1054", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1055", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1056", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1057", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1058", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1059", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="105a", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="105b", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="105c", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="105d", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="105e", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="105f", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1060", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1061", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1062", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1063", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1064", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1065", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1066", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1067", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1068", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="1069", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="106a", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="106b", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="106c", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="106d", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="106e", ATTR{idVendor}=="1366", MODE="666"
      ATTR{idProduct}=="106f", ATTR{idVendor}=="1366", MODE="666"
      #
      KERNEL=="hidraw*", ATTRS{idProduct}=="10*",  ATTRS{idVendor}=="1366", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="f001", ATTRS{idVendor}=="c251", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="f002", ATTRS{idVendor}=="c251", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="2722", ATTRS{idVendor}=="c251", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="0204", ATTRS{idVendor}=="c251", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="f001", ATTRS{idVendor}=="0d28", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="f002", ATTRS{idVendor}=="0d28", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="2722", ATTRS{idVendor}=="0d28", MODE="666"
      KERNEL=="hidraw*", ATTRS{idProduct}=="0204", ATTRS{idVendor}=="0d28", MODE="666"
      #
      ATTR{idProduct}=="1001", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1002", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1003", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1004", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1005", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1006", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1007", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1008", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1009", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="100a", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="100b", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="100c", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="100d", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="100e", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="100f", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1010", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1011", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1012", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1013", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1014", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1015", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1016", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1017", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1018", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1019", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="101a", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="101b", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="101c", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="101d", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="101e", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="101f", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1020", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1021", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1022", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1023", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1024", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1025", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1026", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1027", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1028", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1029", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="102a", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="102b", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="102c", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="102d", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="102e", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="102f", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1050", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1051", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1052", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1053", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1054", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1055", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1056", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1057", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1058", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1059", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="105a", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="105b", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="105c", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="105d", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="105e", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="105f", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1060", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1061", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1062", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1063", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1064", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1065", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1066", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1067", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1068", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="1069", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="106a", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="106b", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="106c", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="106d", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="106e", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="106f", ATTR{idVendor}=="1366", ENV{ID_MM_DEVICE_IGNORE}="1"
      #
      ATTR{idProduct}=="f001", ATTR{idVendor}=="c251", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="f002", ATTR{idVendor}=="c251", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="2722", ATTR{idVendor}=="c251", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0204", ATTR{idVendor}=="c251", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="f001", ATTR{idVendor}=="0d28", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="f002", ATTR{idVendor}=="0d28", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="2722", ATTR{idVendor}=="0d28", ENV{ID_MM_DEVICE_IGNORE}="1"
      ATTR{idProduct}=="0204", ATTR{idVendor}=="0d28", ENV{ID_MM_DEVICE_IGNORE}="1"
      #
      SUBSYSTEM=="tty", ATTRS{idVendor}=="1366", MODE="0666", GROUP="dialout"
      SUBSYSTEM=="tty", ATTRS{idVendor}=="c251", MODE="0666", GROUP="dialout"
      SUBSYSTEM=="tty", ATTRS{idVendor}=="0d28", MODE="0666", GROUP="dialout"
      #
      LABEL="jlink_rules_end"
      # --- END 99-jlink.rules ---
    '';
  };
}
