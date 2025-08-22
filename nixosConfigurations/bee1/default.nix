{ self, lib, ... }:
{
  imports = [
    ./disko.nix
  ];
  # hostname
  networking.hostName = "bee1";
  # custom modules config
  myNixosModules = {
    incusVirtualisationHost.enable = true;
    gitHost.enable = true;
    common.enable = true;
    hardware = {
      enable = true;
      device = "beelink-s10";
    };
  };
}
