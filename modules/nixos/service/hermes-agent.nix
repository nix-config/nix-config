{
  lib,
  pkgs,
  opts,
  config,
  inputs,
  ...
}:
let
  enableModule = opts.service.sops-nix.enable;
  hermes-panel = pkgs.fetchFromGitHub {
    owner = "knightfemale";
    repo = "hermes-panel";
    rev = "fcb5f4f3abba333d206fe94e3e533bfe1c83d15c";
    hash = "sha256-G+M0CFLEmb2AYjXkgi0vwGSXOW6T6iE5AvyUrx27fd8=";
  };
  # hermes-agent 的 nix/pm-packages.nix 会给 patchelf 追加一个只适用于 0.19.2 的补丁
  # nixpkgs 把 patchelf 回退到 0.15.2 (nixpkgs#577387)
  # 需要将 pm 预编译包用的 patchelf 固定回 0.19.2
  pmPackages = lib.filterAttrs (_: lib.isDerivation) (
    pkgs.callPackage "${inputs.hermes-agent}/nix/pm-packages.nix" {
      patchelf = pkgs.patchelf.overrideAttrs (_: {
        version = "0.19.2";
        src = pkgs.fetchurl {
          url = "https://github.com/NixOS/patchelf/releases/download/0.19.2/patchelf-0.19.2.tar.bz2";
          hash = "sha256-1K2aTlxongkRnOLzCpSw6LT5jHhZASPqIWZeNMaSiAE=";
        };
      });
    }
  );
in
{
  imports = [
    inputs.hermes-agent.nixosModules.default
    inputs.sops-nix.nixosModules.sops
  ];
  config = lib.mkIf enableModule {
    sops.secrets = {
      "hermes-agent/.env" = {
        sopsFile = ../../../secrets/hermes-agent/.env;
        format = "dotenv";
        owner = "hermes";
        mode = "0660";
      };
      "hermes-agent/hermes-panel-script.py" = {
        sopsFile = ../../../secrets/hermes-agent/hermes-panel-script.enc;
        format = "binary";
        owner = "hermes";
        mode = "0400";
      };
    };
    services.hermes-agent = {
      enable = true;
      addToSystemPackages = true;
      package = inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        inherit pmPackages;
      };
      extraPlugins = [
        hermes-panel
      ];
      settings = {
        model = {
          provider = "opencode-go";
          default = "deepseek-v4.1-flash";
        };
        web.search_backend = "searxng";
        mcp_servers = {
          mcp-nixos.command = "${lib.getExe pkgs.mcp-nixos}";
          comfyui-workflow-mcp.command = "${lib.getExe pkgs.comfyui-workflow-mcp}";
        };
        skills.create_dir = "\${HERMES_HOME}/extra-skills";
        memory = {
          memory_enabled = false;
          user_profile_enabled = false;
        };
        plugins = {
          enabled = [
            "hermes-panel"
          ];
          entries.hermes-panel.settings.script =
            config.sops.secrets."hermes-agent/hermes-panel-script.py".path;
        };
        gateway.platforms = {
          feishu.enabled = true;
        };
        platform_toolsets = {
          feishu = [
            "clarify"
            "code_execution"
            "cronjob"
            "delegation"
            "file"
            "skills"
            "terminal"
            "todo"
            "vision"
            "web"
          ];
        };
      };
      environmentFiles = [
        config.sops.secrets."hermes-agent/.env".path
      ];
    };
  };
}
