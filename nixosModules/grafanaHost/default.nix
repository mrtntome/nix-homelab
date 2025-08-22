{
  config,
  lib,
  pkgs,
  nixpkgs,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.grafanaHost;
in
{
  options.myNixosModules.grafanaHost = {
    enable = mkEnableOption "Enable grafana";
  };
  config = mkIf cfg.enable {
    services.grafana = {
      enable = true;
      settings.server.http_addr = "0.0.0.0";
    };
    networking.firewall = {
      allowedTCPPorts = [
        3000
      ];
    };
  };
}
