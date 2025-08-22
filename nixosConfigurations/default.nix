{ self, ... }:
let
  lib = self.inputs.nixpkgs.lib;
  myLib = self.lib;
  specialArgs = self.inputs // {
    myLib = myLib;
  };
  myNixosModules = builtins.attrValues self.nixosModules;
  additionalModules = [
    self.inputs.disko.nixosModules.disko
    self.inputs.home-manager.nixosModules.home-manager
  ] ++ myNixosModules;
in
myLib.mkNixosConfigs (myLib.getEntrypointsAttrs ./.) specialArgs additionalModules
