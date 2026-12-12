{ lib, pkgs, ... }:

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

  security.polkit.extraConfig = lib.optionalString (lib.versionOlder pkgs.gnome-remote-desktop.version "51.1") ''
    polkit.addRule(function(action, subject) {
      if (action.id === "org.gnome.displaymanager.displayfactory.manage-user-displays" &&
          subject.user === "gnome-remote-desktop" &&
          subject.system_unit === "gnome-remote-desktop.service")
        return polkit.Result.YES;
      return polkit.Result.NOT_HANDLED;
    });
  '';
}
