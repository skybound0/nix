{ pkgs, ... }:

{
  imports = [
    ./common.nix
  ];

  # save ssh-agent identities for a lil bit
  services.ssh-agent.enable = true;
  services.ssh-agent.defaultMaximumIdentityLifetime = 28800;

  programs.ssh.settings."*".AddKeysToAgent = "yes";

  # terminal password prompt for rbw
  home.packages = [ pkgs.pinentry-curses ];
}
