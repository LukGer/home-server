{ config, ... }:

{
  localServices.seerr = {
    inherit (config.services.seerr) port;
    lan = true;
  };

  services.seerr = {
    enable = true;
    openFirewall = true;
  };
}
