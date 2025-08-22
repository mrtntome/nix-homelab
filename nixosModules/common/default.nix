{
  config,
  lib,
  pkgs,
  nixpkgs,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.common;
in
{
  options.myNixosModules.common = {
    enable = mkEnableOption "Common systems config";
  };
  config = mkIf cfg.enable {
    # enable flakes and nix command
    nix = {
      package = pkgs.nixVersions.stable;
      extraOptions = "experimental-features = nix-command flakes";
      registry.nixpkgs.flake = nixpkgs;
      nixPath = [
        # this is for compatibility between flakes and channels
        "nixpkgs=${nixpkgs}"
      ];
    };
    # enable polkit for security reasons
    security.polkit.enable = true;

    # stateVersion
    system.stateVersion = "25.05";

    # users
    users.users.martin = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPlDqYDp/Cvwkye3sBZD38dEw6ny7oTKHtw0FWtvOBpA"
      ];
      hashedPassword = "$6$5tU28OPcrWrn7NaG$Cnevq46CLZ/bu3nJ4WA2tAFeLTrke3/I317VedP2TSIjZrZub6nCtcNpMxVUVuGAOcs9S1iDqWSh.EA.3jKqx/";
    };

    users.users.root = {
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPlDqYDp/Cvwkye3sBZD38dEw6ny7oTKHtw0FWtvOBpA"
      ];
    };

    # openssh
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
    };
    programs.git.enable = true;
  };
}
