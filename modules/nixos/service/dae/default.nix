{
  config,
  inputs,
  pkgs,
  ...
}:
let
  package = pkgs.dae.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      # Decode base64 payloads embedded in `https://` subscription share links,
      # into standard credential URLs so subscription resolution can parse them.
      ./0001-fix-embedded-base64-https-subscription.patch
      # KernelBTF loads kernel and module BTFs,
      # excluding `<module>.extra` entries from Linux 7.4 CONFIG_DEBUG_INFO_BTF_INLINE.
      # cilium/ebpf v0.22.0 treats every `/sys/kernel/btf` entry except vmlinux as a module,
      # and rejects names containing an extension, breaking CO-RE relocations on such kernels.
      ./0002-fix-btf-extra-entries.patch
    ];
  });

  doona = pkgs.fetchzip {
    url = "https://github.com/Zakkaus/doona/releases/download/v0.1.0-rc.8/doona-0.1.0-rc.8.tar.gz";
    hash = "sha256-7jDxCMpFbWzWhz/rD0jIigsMShnPVZel8o9qhBnFR54=";
    stripRoot = false;
  };
in
{
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops.secrets."dae/config.dae" = {
    sopsFile = ../../../../secrets/dae/config.enc;
    format = "binary";
    owner = "root";
    mode = "0400";
  };

  services.dae = {
    enable = true;
    inherit package;
    configFile = config.sops.secrets."dae/config.dae".path;
  };

  environment.etc."dae/doona".source = doona;
}
