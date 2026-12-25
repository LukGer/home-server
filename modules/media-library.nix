# Shared by the services that write media. Downloads and library must stay on
# one filesystem so imports can hardlink.
{
  users.groups.media = { };
  systemd.tmpfiles.rules = [ "d /srv/media 0755 root media -" ];
}
