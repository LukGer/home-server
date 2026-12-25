{ config, ... }:

{
  imports = [ ../modules/media-library.nix ];

  localServices.radarr.port = config.services.radarr.settings.server.port;

  services.radarr = {
    enable = true;
    group = "media";
  };

  systemd.tmpfiles.rules = [ "d /srv/media/movies 2775 root media -" ];
}
