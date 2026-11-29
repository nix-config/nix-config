{
  lib,
  opts,
  inputs,
  ...
}:
let
  enableModule = opts.display.desktop.enable;
in
{
  imports = [
    inputs.nur.repos.knightfemale.modules.nixos.rustdesk
  ];
  config = lib.mkIf enableModule {
    programs.rustdesk.enable = true;
  };
}
