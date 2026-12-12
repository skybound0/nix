{ ... }:

# rdp server
{
  # https://localhost:47990
  services.sunshine = {
    enable = true;
    autoStart = true;
    # kms capture
    capSysAdmin = true;
  };

  services.gnome.gnome-remote-desktop.enable = true;
  systemd.services.gnome-remote-desktop.wantedBy = [ "graphical.target" ];
}
