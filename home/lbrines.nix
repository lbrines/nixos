{ config, pkgs, ... }:
{
  home.username = "lbrines";
  home.homeDirectory = "/home/lbrines";

  programs.zsh = {
    enable = true;
    shellAliases = {
      k = "kubectl";
      minio = "mc";
    };
  };

  home.packages = with pkgs; [
    awscli2
    azure-cli
    sops
    age
    krew
    stern
    k6
    restic
    anydesk
    teamviewer
  ];

  programs.git.enable = true;
  services.ssh-agent.enable = true;

  home.stateVersion = "24.11";
}
