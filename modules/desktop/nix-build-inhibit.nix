{ pkgs, ... }:

let
  building = pkgs.writeShellScript "nix-building" ''
    cg=$(systemctl show -P ControlGroup nix-daemon.service)
    [ -n "$cg" ] || exit 1
    while read -r pid; do
      [ "$(cat /proc/$pid/comm 2>/dev/null)" = nix-daemon ] || exit 0
    done < /sys/fs/cgroup$cg/cgroup.procs
    exit 1
  '';

  holdWhileBuilding = pkgs.writeShellScript "nix-hold-while-building" ''
    while ${building}; do sleep 5; done
  '';
in
{
  systemd.services.nix-build-inhibit = {
    description = "Inhibit sleep while Nix builds are running";
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.systemd ];
    script = ''
      while true; do
        if ${building}; then
          systemd-inhibit --what=idle:sleep:handle-lid-switch --mode=block \
            --who="nix-daemon" --why="Nix build running" ${holdWhileBuilding}
        fi
        sleep 5
      done
    '';
    serviceConfig.Restart = "always";
  };
}
