inputs@{
  config,
  lib,
  pkgs,
  myLib,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.hardware;
  devices = builtins.mapAttrs (n: v: import v inputs) (myLib.getEntrypointsAttrs ./.);
in
{
  options.myNixosModules.hardware = {
    enable = mkEnableOption "Enable pre-configured hardware configs";
    device = mkOption {
      default = null;
      description = "Hardware configuration for owned devices";
      type = types.nullOr (types.enum (builtins.attrNames devices));
    };
  };
  config = mkMerge [
    (mkIf (cfg.enable && cfg.device == "beelink-s10") (devices."beelink-s10"))
    (mkIf (cfg.enable && cfg.device == "intel-nuc") (devices."intel-nuc"))
    (mkIf (cfg.enable && cfg.device == "thinkpad-t440p") (devices."thinkpad-t440p"))
    (mkIf (cfg.enable && cfg.device == "thinkpad-t14-gen2i") (devices."thinkpad-t14-gen2i"))
  ];
}
