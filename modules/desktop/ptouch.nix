{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.ptouch-print ];

  services.udev.packages = [
    (pkgs.runCommand "ptouch-print-udev-rules" { } ''
      install -Dm644 ${pkgs.ptouch-print.src}/udev/20-usb-ptouch-permissions.rules \
        $out/lib/udev/rules.d/20-usb-ptouch-permissions.rules
    '')
  ];

  services.printing.drivers = [ pkgs.ptouch-driver ];
}
