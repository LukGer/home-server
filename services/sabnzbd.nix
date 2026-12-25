{ config, lib, ... }:

{
  imports = [ ../modules/media-library.nix ];

  localServices.sabnzbd.port = config.services.sabnzbd.settings.misc.port;

  # SABnzbd unpacks downloads with unrar, which has a non-free licence.
  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "unrar";

  services.sabnzbd = {
    enable = true;
    group = "media";
    # Provider logins are entered in the web UI, so they stay out of this repo.
    allowConfigWrite = true;
    settings.misc = {
      host_whitelist = [ config.localServices.sabnzbd.host ];
      # SABnzbd refuses Tailscale addresses unless they are listed as local.
      local_ranges = [ "100.64.0.0/10" ];
      download_dir = "/srv/media/downloads/incomplete";
      complete_dir = "/srv/media/downloads/complete";
      # Radarr and Sonarr need group write access to import.
      permissions = "775";
    };
  };

  systemd.tmpfiles.rules = [ "d /srv/media/downloads 2775 root media -" ];
}
