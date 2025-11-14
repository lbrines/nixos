{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    openconnect
    networkmanager-openvpn
    wireguard-tools
  ];

  networking.wg-quick.interfaces.surfshark = {
    autostart = false;
    address = [ "10.0.0.2/32" ];
    privateKeyFile = "/persist/secrets/vpn/surfshark.key";
    peers = [{
      publicKey = "REPLACE-WG-PUBKEY";
      allowedIPs = [ "0.0.0.0/0" "::/0" ];
      endpoint = "REPLACE-ENDPOINT:51820";
      persistentKeepalive = 25;
    }];
  };
}
