{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.my.rebootToWindows;
  unit = "reboot-to-windows.service";

  rebootToWindows = pkgs.writeShellScriptBin "reboot-to-windows" ''
    exec ${config.systemd.package}/bin/systemctl start --no-ask-password ${unit}
  '';

  desktopItem = pkgs.makeDesktopItem {
    name = "reboot-to-windows";
    desktopName = "Reboot to Windows";
    comment = "Reboot the computer into Windows";
    exec = "${lib.getExe rebootToWindows}";
    icon = "system-reboot";
    categories = [ "System" ];
  };
in
{
  options.my.rebootToWindows = {
    enable = lib.mkEnableOption "a reboot-to-windows command and app launcher (via UEFI BootNext)";
    entryName = lib.mkOption {
      type = lib.types.str;
      default = "Windows Boot Manager";
      description = "label of the UEFI boot entry (as shown by efibootmgr) to boot next";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      rebootToWindows
      desktopItem
    ];

    systemd.services.reboot-to-windows = {
      description = "Reboot into ${cfg.entryName}";
      path = [ pkgs.efibootmgr ];
      serviceConfig.Type = "oneshot";
      script = ''
        entry=$(efibootmgr | sed -n 's/^Boot\([0-9A-Fa-f]\{4\}\)\*\? ${cfg.entryName}\([[:space:]].*\)\?$/\1/p' | head -n 1)
        if [ -z "$entry" ]; then
          echo "no UEFI boot entry named '${cfg.entryName}'" >&2
          exit 1
        fi
        efibootmgr --bootnext "$entry"
        systemctl reboot
      '';
    };

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.systemd1.manage-units" &&
            action.lookup("unit") == "${unit}" &&
            action.lookup("verb") == "start" &&
            subject.local && subject.active && subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';
  };
}
