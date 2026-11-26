let
  keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFbmEd+3bjAPVHZSvA1yLdexdQnSni+Vf9znQ2177G7b beavernotacat@nixos"
  ];
in
{
  "modules/hardware/network/secrets.age".publicKeys = keys;
  "modules/proxies/hysteria/config.yaml.age".publicKeys = keys;
  "modules/proxies/singbox/password.age".publicKeys = keys;
  "modules/proxies/singbox/host.age".publicKeys = keys;
}
