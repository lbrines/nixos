{ pkgs, ... }:
{
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;
    desktopManager.xfce.enable = true;
  };

  environment.systemPackages = with pkgs; [ xfce.xfce4-goodies ];
}
