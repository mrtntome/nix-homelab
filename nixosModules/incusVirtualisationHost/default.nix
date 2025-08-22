{
  config,
  lib,
  pkgs,
  nixpkgs,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.incusVirtualisationHost;
in
{
  options.myNixosModules.incusVirtualisationHost = {
    enable = mkEnableOption "Enable incus";
  };
  config = mkIf cfg.enable {
    virtualisation.incus = {
      enable = true;
      ui.enable = true;
    };
    networking = {
      nftables.enable = true;
      useDHCP = false;
      dhcpcd.enable = false;
      firewall = {
        enable = true;
        allowedTCPPorts = [
          8443
          8444
        ];
      };
    };
    systemd.network = {
      enable = true;
      netdevs = {
        "20-vlan40" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "vlan40";
          };
          vlanConfig.Id = 40;
        };
        "20-vlan50" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "vlan50";
          };
          vlanConfig.Id = 50;
        };
        "20-br50" = {
          netdevConfig = {
            Kind = "bridge";
            Name = "br50";
          };
        };
      };
      networks = {
        "30-enp1s0" = {
          matchConfig.Name = "enp1s0";
          vlan = [
            "vlan40"
            "vlan50"
          ];
          networkConfig = {
            DHCP = "no";
            LinkLocalAddressing = "no";
          };
          linkConfig.RequiredForOnline = "carrier";
        };
        "40-vlan40" = {
          matchConfig.Name = "vlan40";
          networkConfig.DHCP = "ipv4";
        };
        "40-vlan50" = {
          matchConfig.Name = "vlan50";
          networkConfig = {
            DHCP = "no";
            Bridge = "br50";
          };
          linkConfig.RequiredForOnline = "enslaved";
        };
        "50-br50" = {
          matchConfig.Name = "br50";
          bridgeConfig = { };
          networkConfig.LinkLocalAddressing = "no";
          linkConfig.RequiredForOnline = "carrier";
        };
      };
    };
    boot.initrd = {
      network = {
        enable = true;
        ssh = {
          enable = true;
          ignoreEmptyHostKeys = true;
          extraConfig = "HostKey /etc/secrets/initrd/ssh_host_rsa_key";
        };
      };
      systemd = {
        initrdBin = [
          pkgs.cryptsetup
          pkgs.jq
          pkgs.openssh
        ];
        services = {
          "gen-ssh-hostkey" = {
            wantedBy = [ "sshd.service" ];
            before = [
              "initrd-switch-root.target"
              "shutdown.target"
            ];
            wants = [ "systemd-udev-settle.service" ];
            after = [
              "systemd-modules-load.service"
              "systemd-udev-settle.service"
            ];
            script = ''
              mkdir -p /etc/secrets/initrd
              yes | ssh-keygen -t rsa -N "" -f /etc/secrets/initrd/ssh_host_rsa_key
            '';
            conflicts = [
              "initrd-switch-root.target"
              "shutdown.target"
            ];
            unitConfig.DefaultDependencies = "no";
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
          };
          "clevis-jwefromheader-crypted-root" = {
            wantedBy = [ "cryptsetup-clevis-crypted-root.service" ];
            before = [
              "systemd-cryptsetup@crypted\x2droot.service"
              "initrd-switch-root.target"
              "shutdown.target"
            ];
            wants = [ "systemd-udev-settle.service" ];
            after = [
              "systemd-modules-load.service"
              "systemd-udev-settle.service"
            ];
            script = ''
              mkdir -p /etc/clevis
              cryptsetup token export --token-id=0 /dev/disk/by-path/pci-0000\:00\:17.0-ata-1-part2 | jq -jr '"\(.jwe.protected).\(.jwe.encrypted_key).\(.jwe.iv).\(.jwe.ciphertext).\(.jwe.tag)"' > /etc/clevis/crypted-root.jwe
            '';
            conflicts = [
              "initrd-switch-root.target"
              "shutdown.target"
            ];
            unitConfig.DefaultDependencies = "no";
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
          };
          "clevis-jwefromheader-crypted-storage" = {
            wantedBy = [ "cryptsetup-clevis-crypted-storage.service" ];
            before = [
              "systemd-cryptsetup@crypted\x2dstorage.service"
              "initrd-switch-root.target"
              "shutdown.target"
            ];
            wants = [ "systemd-udev-settle.service" ];
            after = [
              "systemd-modules-load.service"
              "systemd-udev-settle.service"
            ];
            script = ''
              mkdir -p /etc/clevis
              cryptsetup token export --token-id=0 /dev/disk/by-path/pci-0000\:00\:17.0-ata-2-part1 | jq -jr '"\(.jwe.protected).\(.jwe.encrypted_key).\(.jwe.iv).\(.jwe.ciphertext).\(.jwe.tag)"' > /etc/clevis/crypted-storage.jwe
            '';
            conflicts = [
              "initrd-switch-root.target"
              "shutdown.target"
            ];
            unitConfig.DefaultDependencies = "no";
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
          };
        };
        network = {
          enable = true;
          wait-online = {
            enable = true;
            anyInterface = true;
          };
          netdevs = {
            "20-vlan40" = {
              netdevConfig = {
                Kind = "vlan";
                Name = "vlan40";
              };
              vlanConfig.Id = 40;
            };
          };
          networks = {
            "30-enp1s0" = {
              matchConfig.Name = "enp1s0";
              vlan = [
                "vlan40"
              ];
              networkConfig = {
                DHCP = "no";
                LinkLocalAddressing = "no";
              };
            };
            "40-vlan40" = {
              matchConfig.Name = "vlan40";
              networkConfig.DHCP = "ipv4";
            };
          };
        };
      };
      clevis = {
        enable = true;
        useTang = true;
        devices = {
          "crypted-root" = {
            secretFile = "/dev/null";
          };
          "crypted-storage" = {
            secretFile = "/dev/null";
          };
        };
      };
    };
    environment.systemPackages = with pkgs; [
      clevis
    ];
    services.prometheus.exporters.node = {
      enable = true;
      port = 9100;
      openFirewall = true;
      enabledCollectors = [
        "systemd"
      ];
    };
  };
}
