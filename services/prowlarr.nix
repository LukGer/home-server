{ config, ... }:

{
  localServices.prowlarr.port = config.services.prowlarr.settings.server.port;

  services.prowlarr.enable = true;
}
