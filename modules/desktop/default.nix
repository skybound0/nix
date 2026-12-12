{ lib, ... }:

{
  imports = [
    ./audio.nix
    ./boot.nix
    ./gnome.nix
    ./nix-build-inhibit.nix
    ./plymouth.nix
    ./ptouch.nix
    ./remote-desktop.nix
    ./services.nix
  ];

  networking.networkmanager.enable = true;
  systemd.network.wait-online.enable = false;

  time.timeZone = lib.mkForce null;
}
