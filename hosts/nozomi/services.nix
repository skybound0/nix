{ config, lib, pkgs, ... }:

let
  pamExec = "${config.security.pam.package}/lib/security/pam_exec.so";

  # lid state reporter 2000
  lidClosed = pkgs.writeShellScript "lid-closed" ''
    for f in /proc/acpi/button/lid/*/state; do
      [ -r "$f" ] || continue
      read -r _ state < "$f"
      [ "$state" = closed ] && exit 0
    done
    exit 1
  '';
in
{
  # skip pam_fprintd when lid is closed
  options.security.pam.services = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { config, ... }:
        {
          rules.auth.lidclosed = lib.mkIf (config.fprintAuth && config.useDefaultRules) {
            order = config.rules.auth.fprintd.order - 10;
            control = "[success=1 default=ignore]";
            modulePath = pamExec;
            args = [
              "quiet"
              "${lidClosed}"
            ];
          };
        }
      )
    );
  };

  config = {
    services.fprintd.enable = true;

    # the lock screen often starts a fingerprint verify just as the lid-close suspend begins;
    # the goodix reader gets reset on resume, killing that verify, and gnome-shell never retries.
    # restarting fprintd after resume drops the stale session so a fresh one is started.
    systemd.services.fprintd-resume =
      let
        sleepTargets = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
      in
      {
        description = "Restart fprintd after resume";
        after = sleepTargets;
        wantedBy = sleepTargets;
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${config.systemd.package}/bin/systemctl try-restart fprintd.service";
        };
      };
  };
}
