{ self, modulesPath, lib, pkgs, nixpkgs, ... }:
{
  imports = [
    "${modulesPath}/virtualisation/incus-virtual-machine.nix"
  ];

  environment.systemPackages = [
    pkgs.rsync
  ];

  networking = {
    hostName = "provisory";
    dhcpcd.enable = false;
    useDHCP = false;
    useHostResolvConf = false;
    firewall = {
      enable = true;
      allowedTCPPorts = [
        6443
        443
        80
      ];
    };
  };
  systemd.network = {
    enable = true;
    networks."50-enp5s0" = {
      matchConfig.Name = "enp5s0";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      linkConfig.RequiredForOnline = "routable";
    };
    wait-online.anyInterface = true;
  };
  services = {
    tailscale.enable = true;
  };
  nix = {
    package = pkgs.nixVersions.stable;
    extraOptions = "experimental-features = nix-command flakes";
    registry.nixpkgs.flake = nixpkgs;
    nixPath = [
      "nixpkgs=${nixpkgs}"
    ];
  };
  security.polkit.enable = true;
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
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };
  services.k3s = {
    enable = true;
  };
  system.stateVersion = "24.11";
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}