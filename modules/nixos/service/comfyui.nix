{
  pkgs,
  opts,
  ...
}:
let
  gpuType = opts.hardware.graphics.type;
  isNvidia = (gpuType == "nvidia") || (gpuType == "nvidia-open");
  inherit (opts.service.comfyui)
    extraArgs
    listen
    models
    port
    ;
  # torch/triton/torchvision 换成预编译 CUDA wheel, 避免源码构建 CUDA torch
  package = pkgs.comfyui.override {
    python3 =
      if isNvidia then
        (pkgs.python3Packages.overrideScope (
          final: prev: {
            torch = prev.torch-bin;
            torchvision = prev.torchvision-bin;
            triton = prev.triton-bin;
          }
        )).python
      else
        pkgs.python3;
  };
in
{
  config = {
    services.comfyui = {
      enable = true;
      inherit package;
      inherit
        extraArgs
        listen
        models
        port
        ;
    };
  };
}
