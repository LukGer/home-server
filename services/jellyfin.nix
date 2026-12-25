{
  localServices.jellyfin = {
    port = 8096;
    lan = true;
  };

  services.jellyfin = {
    enable = true;
    openFirewall = true;

    # What the Radeon RX 5700 XT can do. Only applied on Jellyfin's first
    # start; after that, change it in the dashboard.
    hardwareAcceleration = {
      enable = true;
      type = "vaapi";
      device = "/dev/dri/renderD128";
    };
    transcoding = {
      hardwareDecodingCodecs = {
        h264 = true;
        hevc = true;
        hevc10bit = true;
        vp9 = true;
      };
      hardwareEncodingCodecs.hevc = true;
    };
  };

  hardware.graphics.enable = true;
  hardware.enableRedistributableFirmware = true;
  users.users.jellyfin.extraGroups = [ "render" "video" ];
}
