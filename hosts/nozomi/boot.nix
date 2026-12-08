{ pkgs, ... }:

{
  boot = {
    # smol because esp is shared with windows
    lanzaboote.configurationLimit = 3;

    plymouth = {
      enable = true;
      themePackages = [ pkgs.mikuboot ];
      theme = "mikuboot";
      extraConfig = ''
        [Daemon]
        DeviceScale=an-integer-scaling-factor
      '';
    };

    consoleLogLevel = 3;
    initrd.verbose = false;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];

    loader.timeout = 0;
  };
}
