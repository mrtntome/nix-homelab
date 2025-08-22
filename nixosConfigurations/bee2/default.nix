{ self, lib, ... }:
{
  imports = [
    ./disko.nix
  ];
  # hostname
  networking.hostName = "bee2";
  # custom modules config
  myNixosModules.common.enable = true;
  myNixosModules.hardware = {
    enable = true;
    device = "beelink-s10";
  };
  myNixosModules = {
    incusVirtualisationHost.enable = true;
    prometheusHost.enable = true;
  };
}
