{
  config,
  lib,
  pkgs,
  nixpkgs,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.gitHost;
in
{
  options.myNixosModules.gitHost = {
    enable = mkEnableOption "Enable git";
  };
  config = mkIf cfg.enable {
    programs.git = {
      enable = true;
      lfs.enable = true;
    };
    services.soft-serve = {
      enable = true;
      settings = {
        name = "Soft Serve";
        log_format = "text";
        ssh = {
          listen_addr = ":23231";
          public_url = "ssh:///localhost:23231";
          max_timeout = 30;
          idle_timeout = 120;
        };
      };
    };
    networking.firewall = {
      allowedTCPPorts = [
        23231
      ];
    };
  };
}
