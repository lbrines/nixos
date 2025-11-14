{ pkgs, ... }:
{
  services.zramSwap = {
    enable = true;
    memoryPercent = 50;
    priority = 100;
  };

  services.auto-cpufreq.enable = true;
  services.power-profiles-daemon.enable = true;
  powerManagement.powertop.enable = true;
}
