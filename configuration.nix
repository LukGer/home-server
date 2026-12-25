{ pkgs, ... }:

{
  system.stateVersion = "26.11";

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "lukger-home";
  time.timeZone = "Europe/Vienna";
  console.keyMap = "de";

  users.mutableUsers = false;
  users.users.lukger = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN9jsz+KAgfKrmbTW98X/6A6fNmmKNCpY5XpfOgagDg8"
    ];
  };
  # lukger has no password: SSH keys are the only way in.
  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.tailscale.enable = true;

  services.avahi = {
    enable = true;
    openFirewall = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };

  programs.fish.enable = true;
  environment.systemPackages = with pkgs; [ git htop neovim ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "@wheel" ];
  };
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };
}
