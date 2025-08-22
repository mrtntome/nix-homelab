{
  description = "Homelab Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-24.11";
    deploy-rs.url = "github:serokell/deploy-rs";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-24.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-24.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      systems,
      nixpkgs,
      deploy-rs,
      treefmt-nix,
      disko,
      home-manager,
      nixvim,
      ...
    }:
    let
      # Small tool to iterate over each systems
      eachSystem = f: nixpkgs.lib.genAttrs (import systems) (system: f nixpkgs.legacyPackages.${system});
      # Eval the treefmt modules from ./treefmt.nix
      treefmtEval = eachSystem (pkgs: treefmt-nix.lib.evalModule pkgs ./treefmt.nix);
    in
    {
      # for `nix fmt`
      formatter = eachSystem (pkgs: treefmtEval.${pkgs.system}.config.build.wrapper);
      lib = import ./lib inputs;
      nixosModules = import ./nixosModules inputs;
      nixosConfigurations = import ./nixosConfigurations inputs;
      deploy.nodes = {
        bee1 = {
          hostname = "192.168.40.11";
          profiles.system = {
            user = "root";
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.bee1;
            sshUser = "root";
            remoteBuild = true;
          };
        };
        bee2 = {
          hostname = "192.168.40.12";
          profiles.system = {
            user = "root";
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.bee2;
            sshUser = "root";
            remoteBuild = true;
          };
        };
        bee3 = {
          hostname = "192.168.40.13";
          profiles.system = {
            user = "root";
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.bee3;
            sshUser = "root";
            remoteBuild = true;
          };
        };
        provisory = {
          hostname = "192.168.50.10";
          profiles.system = {
            user = "root";
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.provisory;
            sshUser = "root";
            remoteBuild = true;
          };
        };
        hyperion = {
          hostname = "192.168.10.124";
          profiles.system = {
            user = "root";
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.provisory;
            sshUser = "root";
            remoteBuild = true;
            autoRollback = false;
            magicRollback = false;
          };
        };
      };
      checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;
    };
}
