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

  hardware.printers.ensurePrinters = [
    {
      name = "PT-P750W";
      description = "Brother PT-P750W (USB)";
      deviceUri = "usb://Brother/PT-P750W";
      model = "ptouch-driver/Brother-PT-P700-ptouch-pt.ppd.gz";
      ppdOptions.PageSize = "tz-24";
    }
    # {
    #   name = "PT-P750W-WiFi";
    #   description = "Brother PT-P750W (Wi-Fi)";
    #   deviceUri = "socket://<printer-ip>:9100";
    #   model = "ptouch-driver/Brother-PT-P700-ptouch-pt.ppd.gz";
    #   ppdOptions.PageSize = "tz-24";
    # }
  ];
}
