{ self, nixvim,  ... }:
let
  myLib = self.lib;
in
myLib.mkNixosModules (myLib.getEntrypointsAttrs ./.)
