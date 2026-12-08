{ ... }:

{
  imports = [
    ./networking.nix
    ./nextcloud.nix
    ./packages.nix
    ./pin-login.nix
    ./reboot-to-windows.nix
    ./secrets.nix
    ./services.nix
    ./ssh-inhibit.nix
    ./ssh.nix
    ./system.nix
  ];
}
