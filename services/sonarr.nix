{ config, ... }:

{
  imports = [ ../modules/media-library.nix ];

  localServices.sonarr.port = config.services.sonarr.settings.server.port;

  services.sonarr = {
    enable = true;
    group = "media";
  };

  systemd.tmpfiles.rules = [ "d /srv/media/tv 2775 root media -" ];
}
