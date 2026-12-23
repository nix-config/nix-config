{
  pkgs,
  ...
}:
{
  config = {
    programs.opencode = {
      enable = true;
      extraPackages = with pkgs; [
        gh
        jq
        nodejs
        python3
      ];
      settings = {
        plugins = [
          "billion-context@0.1.219"
          "oh-my-opencode-slim@3.0.10"
        ];
        compaction.auto = false;
      };
    };
  };
}
