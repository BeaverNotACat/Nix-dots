{ config, ... }:
{
  boot.kernelModules = [ "tun" ];

  age.secrets.singbox-password.file = ./password.age;
  age.secrets.singbox-host.file = ./host.age;

  services.sing-box = {
    enable = true;

    settings = {
      log.level = "info";
      inbounds = [
        {
          type = "tun";
          tag = "tun-in";

          interface_name = "tun0";

          address = [
            "172.19.0.1/30"
            "fdfe:dcba:9876::1/126"
          ];

          mtu = 1400;

          auto_route = true;
          auto_redirect = true;
          strict_route = true;
        }
      ];

      outbounds = [
        {
          type = "hysteria2";
          tag = "proxy";

          server = {
            _secret = config.age.secrets.singbox-host.path;
          };
          server_port = 443;
          domain_resolver = "local";

          password = {
            _secret = config.age.secrets.singbox-password.path;
          };

          tls = {
            enabled = true;
            server_name = "beavernotacat.me";
            insecure = false;
          };
        }

        {
          type = "direct";
          tag = "direct";
        }
      ];

      dns = {
        servers = [
          {
            type = "local";
            tag = "local";
          }
          {
            type = "https";
            tag = "cloudflare";
            server = "1.1.1.1";
            server_port = 443;
            path = "/dns-query";
          }
        ];

        final = "cloudflare";
      };

      http_clients = [
        {
          tag = "direct";
          detour = "direct";
        }
      ];

      route = {
        default_domain_resolver = "cloudflare";
        auto_detect_interface = true;

        rule_set = [
          {
            tag = "geoip-ru";
            type = "remote";
            format = "binary";
            url = "https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs";
            download_detour = "direct";
            update_interval = "1d";
          }

          {
            tag = "geosite-category-ru";
            type = "remote";
            format = "binary";
            url = "https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs";
            download_detour = "direct";
            update_interval = "1d";
          }

          {
            tag = "geosite-category-ip-geo-detect";
            type = "remote";
            format = "binary";
            url = "https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ip-geo-detect.srs";
            download_detour = "direct";
            update_interval = "1d";
          }
        ];

        rules = [
          {
            action = "sniff";
          }
          {
            protocol = "dns";
            action = "hijack-dns";
          }
          {
            rule_set = [
              "geoip-ru"
              "geosite-category-ru"
              "geosite-category-ip-geo-detect"
            ];

            action = "route";
            outbound = "direct";
          }
          {
            ip_is_private = true;
            action = "route";
            outbound = "direct";
          }
        ];
        final = "proxy";
      };
    };
  };
}
