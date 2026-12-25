# lukger-home

The NixOS configuration for my home server.

- `configuration.nix`: the base system
- `services/`: one file per app; add or remove its line in `flake.nix`
- `modules/`: what the apps share, including local DNS

## Local names

Every app that sets `localServices.<name>.port` gets `http://<name>.home`.
Apps are only reachable over Tailscale unless they also set `lan = true`.

Devices have to use the server for DNS:

- **Tailscale:** in the admin console, add the server's Tailscale IP as a
  nameserver restricted to `home`.
- **Home network:** reserve a fixed IP for the server in the router, then hand
  it out as the DNS server. If the server is down, those devices lose DNS.

The network card's name is set in `modules/local-services.nix`.

## Install

This erases the server. Copy off anything worth keeping first.

1. Set the disk in `disk.nix`, using a name from `ls -l /dev/disk/by-id`.
2. Boot the server from the NixOS installer in UEFI mode, run `passwd`, and
   note its IP address.
3. From a machine with Nix:

   ```sh
   nix run github:nix-community/nixos-anywhere -- \
     --flake .#lukger-home \
     --generate-hardware-config nixos-generate-config ./hardware-configuration.nix \
     --build-on remote \
     --target-host nixos@<ip>
   ```

4. Commit the generated `hardware-configuration.nix`.
5. On the server, run `sudo tailscale up`.

## Update

On the server, from a clone of this repo:

```sh
nix flake update
sudo nixos-rebuild switch --flake .#lukger-home
```

Undo a bad update with `sudo nixos-rebuild switch --rollback`, or pick an older
generation in the boot menu.
