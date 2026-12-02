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
in
{
  imports = [
    # TODO: NixOS/nixpkgs#543514
    inputs.nur.repos.knightfemale.modules.nixos.openlist
    inputs.sops-nix.nixosModules.sops
  ];
  config = lib.mkIf enableModule {
    sops.secrets."openlist/jwt-secret" = {
      sopsFile = ../../../secrets/openlist/jwt-secret.enc;
      format = "binary";
      owner = "openlist";
      group = "openlist";
      mode = "0400";
    };
    services.openlist = {
      enable = true;
      extraPackages = with pkgs; [
        ffmpeg-headless
      ];
      settings = {
        scheme.address = "0.0.0.0";
        jwt_secret._secret = config.sops.secrets."openlist/jwt-secret".path;
      };
    };
  };
}
