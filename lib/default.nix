{ self, ... }:
let
  lib = self.inputs.nixpkgs.lib;
in
rec {
  mkConfig =
    entrypoint: specialArgs: additionalModules:
    lib.nixosSystem {
      specialArgs = specialArgs;
      modules = [ entrypoint ] ++ additionalModules;
    };
  mkNixosConfigs =
    entrypointsAttrs: specialArgs: additionalModules:
    builtins.mapAttrs (n: v: mkConfig v specialArgs additionalModules) entrypointsAttrs;
  getDirsAttrs =
    path:
    let
      dirsNames = builtins.attrNames (
        lib.attrsets.filterAttrs (n: v: v == "directory") (builtins.readDir path)
      );
      dirsAttrs = builtins.listToAttrs (
        map (d: {
          name = d;
          value = lib.path.append path d;
        }) dirsNames
      );
    in
    dirsAttrs;
  getEntrypointsAttrs =
    path:
    let
      dirsAttrs = getDirsAttrs path;
      entrypointsAttrs = lib.attrsets.mapAttrs (n: v: lib.path.append v "default.nix") dirsAttrs;
    in
    lib.attrsets.filterAttrs (n: v: builtins.pathExists v) entrypointsAttrs;
  mkNixosModules = entrypointsAttrs: builtins.mapAttrs (n: v: { imports = [ v ]; }) entrypointsAttrs;
}
