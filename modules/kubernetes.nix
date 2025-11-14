{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    kubectl
    k9s
    helm
    minikube
    kubectx
    kubens
    kustomize
    stern
  ];

  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
