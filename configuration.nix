{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./modules/docker.nix
    ./modules/kubernetes.nix
    ./modules/browsers.nix
    ./modules/bluetooth.nix
    ./modules/keyboard.nix
    ./modules/energy.nix
    ./modules/vpn.nix
    ./modules/xfce.nix
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    warn-dirty = false;
  };

  networking = {
    hostName = "ellie";
    networkmanager.enable = true;
    firewall.enable = true;
  };

  time.timeZone = "America/Argentina/Buenos_Aires";
  i18n.defaultLocale = "en_US.UTF-8";

  programs.zsh.enable = true;
  users.users.lbrines = {
    isNormalUser = true;
    description = "Leopoldo Brines";
    extraGroups = [ "wheel" "networkmanager" "docker" "libvirtd" "vboxusers" ];
    shell = pkgs.zsh;
  };

  services.printing.enable = true;
  services.fwupd.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  virtualisation.libvirtd.enable = true;

  system.stateVersion = "24.11";
}
