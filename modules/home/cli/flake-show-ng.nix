{
  pkgs,
  ...
}:
{
  config = {
    home.packages = with pkgs; [
      flake-show-ng
    ];
  };
}
