# Gives every entry in `localServices` a name on the home network:
# http://<name>.home, resolved by dnsmasq and proxied by Caddy.
{ config, lib, ... }:

let
  domain = "home";
  lanInterface = "enp37s0";
  tailscaleInterface = "tailscale0";
  tailscaleRange = "100.64.0.0/10";

  interfacesFor = service:
    [ tailscaleInterface ] ++ lib.optional service.lan lanInterface;
in
{
  options.localServices = lib.mkOption {
    default = { };
    description = "Web services to publish, by name.";
    type = lib.types.attrsOf (lib.types.submodule ({ name, ... }: {
      options = {
        port = lib.mkOption {
          type = lib.types.port;
          description = "Local port the service listens on.";
        };
        lan = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Whether the home network may use it, not just Tailscale.";
        };
        host = lib.mkOption {
          type = lib.types.str;
          readOnly = true;
          default = "${name}.${domain}";
          description = "The service's DNS name.";
        };
      };
    }));
  };

  config = {
    services.dnsmasq = {
      enable = true;
      resolveLocalQueries = false;
      settings = {
        interface = [ lanInterface tailscaleInterface ];
        # Tailscale's interface appears after dnsmasq has started.
        bind-dynamic = true;

        no-resolv = true;
        server = [ "9.9.9.9" "1.1.1.1" ];
        domain-needed = true;
        bogus-priv = true;
        local = "/${domain}/";

        # Answer with the address of the interface the query came in on.
        localise-queries = true;
        interface-name = lib.concatMap
          (service: map (interface: "${service.host},${interface}/4") (interfacesFor service))
          (lib.attrValues config.localServices);
      };
    };

    services.caddy = {
      enable = true;
      virtualHosts = lib.mapAttrs'
        (_: service: lib.nameValuePair "http://${service.host}" {
          extraConfig = ''
            ${lib.optionalString (!service.lan) ''
              @outsideTailscale not remote_ip ${tailscaleRange}
              abort @outsideTailscale
            ''}
            reverse_proxy localhost:${toString service.port}
          '';
        })
        config.localServices;
    };

    networking.firewall = {
      allowedTCPPorts = [ 53 80 ];
      allowedUDPPorts = [ 53 ];
    };
  };
}
