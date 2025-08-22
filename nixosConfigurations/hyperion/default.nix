{ self, lib, ... }:
{
  imports = [
    ./disko.nix
  ];
  # hostname
  networking.hostName = "hyperion";
  # custom modules config
  myNixosModules = {
    hardware = {
      enable = true;
      device = "thinkpad-t14-gen2i";
    };
    common.enable = true;
    workstationHost.enable = true;
  };
}
