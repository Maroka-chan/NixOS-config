{
  pkgs,
  lib,
  config,
  username,
  inputs,
  ...
}:
with lib; let
  module_name = "vscode";
  cfg = config.configured.programs."${module_name}";

  # FIXME: nixos-26.05 ships VS Code >= 1.122, which bundles ripgrep under
  # @vscode/ripgrep-universal, but its postPatch still replaces the old
  # @vscode/ripgrep path (https://github.com/NixOS/nixpkgs/issues/584492).
  # Remove once the fix or the version revert reaches nixos-26.05.
  vscode = pkgs.vscode.overrideAttrs (old:
    optionalAttrs (versionAtLeast old.version "1.122.0") {
      postPatch = let
        inherit (pkgs.stdenv.hostPlatform) node;
      in
        replaceStrings
        ["resources/app/node_modules/@vscode/ripgrep/bin/rg"]
        ["resources/app/node_modules/@vscode/ripgrep-universal/bin/${node.platform}-${node.arch}/rg"]
        old.postPatch;
    });
  # END OF FIX
in {
  options.configured.programs."${module_name}" = {
    enable = mkEnableOption "Enable Visual Studio Code Editor";
  };

  config = mkIf cfg.enable {
    nixpkgs.overlays = [
      inputs.nix4vscode.overlays.default
    ];
    home-manager.users.${username} = {
      programs.vscode = {
        enable = true;
        package = vscode;
        mutableExtensionsDir = false;
        profiles.default = {
          enableUpdateCheck = false;
          enableExtensionUpdateCheck = false;
          extensions = pkgs.nix4vscode.forVscodeVersion "${pkgs.vscode.version}" [
            "ms-python.python"
            "jnoortheen.nix-ide"
            "rust-lang.rust-analyzer"
            "mads-hartmann.bash-ide-vscode"
            "monokai.theme-monokai-pro-vscode"
            "arrterian.nix-env-selector"
            "ms-vscode-remote.remote-ssh"
            "yocto-project.yocto-bitbake"
          ];
          userSettings = {
            "editor.fontFamily" = "'CaskaydiaCove Nerd Font', 'Droid Sans Mono', 'monospace', monospace";
            "telemetry.telemetryLevel" = "off";
            "telemetry.feedback.enabled" = false;
            "workbench.welcomePage.extraAnnouncements" = false;
            "workbench.colorTheme" = "Monokai Pro (Filter Spectrum)";
            "workbench.iconTheme" = "Monokai Pro (Filter Spectrum) Icons";
            "nixEnvSelector.useFlakes" = true;
            "files.watcherExclude" = {
              "build/sstate-cache/**" = true;
              "build/downloads/**" = true;
              "build/tmp/**" = true;
            };
            "search.exclude" = {
              "build/sstate-cache/**" = true;
              "build/downloads/**" = true;
              "build/tmp/**" = true;
            };
            "files.exclude" = {
              "build/sstate-cache/**" = true;
              "build/downloads/**" = true;
              "build/tmp/**" = true;
            };
          };
        };
      };
    };
  };
}
