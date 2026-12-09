{ lib, pkgs, ... }:

let
  cacheUrl = "http://mizuho:5000";
  stateDir = "/run/nix-mizuho";

  # check mizuho status
  probe = pkgs.writeShellScript "nix-mizuho-probe" ''
    reachable() { timeout 2 bash -c "</dev/tcp/mizuho/$1" 2>/dev/null; }

    mkdir -p ${stateDir}

    if reachable 5000; then
      conf="extra-substituters = ${cacheUrl}"
    else
      conf=""
    fi
    if reachable 22; then
      machines=$(cat /etc/nix/machines)
    else
      machines=""
    fi

    # Atomic replace so a concurrent nix invocation never sees a partial file.
    printf '%s\n' "$conf" > ${stateDir}/nix.conf.tmp
    mv ${stateDir}/nix.conf.tmp ${stateDir}/nix.conf
    printf '%s\n' "$machines" > ${stateDir}/machines.tmp
    mv ${stateDir}/machines.tmp ${stateDir}/machines
  '';
in
{
  nix.distributedBuilds = true;
  nix.buildMachines = [
    {
      hostName = "mizuho";
      system = "x86_64-linux";
      protocol = "ssh-ng";
      sshUser = "nix-ssh";
      sshKey = "/etc/ssh/ssh_host_ed25519_key";
      maxJobs = 4;
      speedFactor = 4;
      supportedFeatures = [
        "nixos-test"
        "benchmark"
        "big-parallel"
        "kvm"
      ];
    }
  ];

  programs.ssh.knownHosts.mizuho.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKfedV5mWR4shBFHteYBfMybNWvzIGfp6bqJv5ky4eaz";

  programs.ssh.extraConfig = ''
    Host mizuho
      ConnectTimeout 5
  '';

  nix.settings = {
    builders-use-substitutes = true;
    connect-timeout = 5;
    fallback = true;

    # only use mizuho if probe successful
    builders = "@${stateDir}/machines";
    trusted-substituters = [ cacheUrl ];
    trusted-public-keys = [ (lib.fileContents ../../secrets/nix-cache-key.pub) ];
  };

  nix.extraOptions = ''
    !include ${stateDir}/nix.conf
  '';

  systemd.services.nix-mizuho-probe = {
    description = "Check whether mizuho is reachable for Nix substitution/builds";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.bash pkgs.coreutils ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = probe;
    };
  };

  systemd.timers.nix-mizuho-probe = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "10s";
      OnUnitActiveSec = "30s";
      AccuracySec = "1s";
    };
  };
}
