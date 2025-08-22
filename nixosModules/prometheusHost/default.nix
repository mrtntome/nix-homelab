{
  config,
  lib,
  pkgs,
  nixpkgs,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.prometheusHost;
in
{
  options.myNixosModules.prometheusHost = {
    enable = mkEnableOption "Enable prometheus";
  };
  config = mkIf cfg.enable {
    services.prometheus = {
      enable = true;
      globalConfig = {
        scrape_interval = "10s";
      };
      scrapeConfigs = [
        {
          job_name = "node";
          static_configs = [
            {
              targets = [
                "192.168.40.11:9100"
                "192.168.40.12:9100"
                "192.168.40.13:9100"
              ];
            }
          ];
        }
      ];
    };
    networking.firewall = {
      allowedTCPPorts = [
        9090
      ];
    };
  };
}
