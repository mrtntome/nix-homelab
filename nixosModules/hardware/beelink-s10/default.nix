{
  config,
  lib,
  pkgs,
  myLib,
  ...
}:
{
  # audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # gpu
  hardware.graphics.extraPackages = with pkgs; [
    intel-vaapi-driver
    libvdpau-va-gl
    intel-media-driver
  ];
  environment.variables = {
    VDPAU_DRIVER = lib.mkIf config.hardware.graphics.enable (lib.mkDefault "va_gl");
  };

  # bluetooth
  hardware.bluetooth.enable = true;

  # bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.systemd.enable = true;

  # ssd
  services.fstrim.enable = lib.mkDefault true;

  # kernel modules
  boot.initrd.availableKernelModules = [
    "usbhid"
    "ehci_pci"
    "xhci_pci"
    "usb_storage"
    "ahci"
    "sd_mod"
    "sdhci_pci"
    "dm-snapshot"
    "r8169"
    "bridge"
  ];
  boot.initrd.kernelModules = [
    "dm-snapshot"
    "r8169"
    "bridge"
    "8021q"
  ];
  boot.extraModulePackages = [ ];
  boot.kernelModules = [
    "kvm-intel"
    "r8169"
    "8021q"
  ];
  boot.kernelParams = [
    "quiet"
  ];

  # firmware and microcode
  hardware.enableRedistributableFirmware = lib.mkDefault true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # power and brightness
  services.thermald.enable = lib.mkDefault true;
  services.tlp.enable = lib.mkDefault true;

  # nixpkgs architecture
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  nixpkgs.system = "x86_64-linux";
}
