{
  lib,
  pkgs,
  opts,
  ...
}:
let
  gpuType = opts.hardware.graphics.type;
  enableModule = (gpuType == "nvidia") || (gpuType == "nvidia-open");
  inherit (opts.service.llama-cpp)
    host
    port
    modelSettings
    extraSettings
    ;
in
{
  config = lib.mkIf enableModule {
    services.llama-cpp = {
      enable = true;
      package = pkgs.llama-cpp-cuda;
      settings = lib.attrsets.mergeAttrsList [
        {
          inherit
            host
            port
            ;
        }
        modelSettings
        extraSettings
      ];
      # 是否开放防火墙端口
      openFirewall = true;
    };
  };
}
