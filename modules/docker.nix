{ config, pkgs, ... }:
{
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      "data-root" = "/home/lbrines/system/docker";
      "log-driver" = "json-file";
      "log-opts" = { "max-size" = "50m"; "max-file" = "4"; };
    };
  };

  environment.systemPackages = with pkgs; [ docker-compose dive ];
}
