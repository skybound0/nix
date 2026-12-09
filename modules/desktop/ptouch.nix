{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.ptouch-cli
    pkgs.ptouch-gui
  ];

  services.udev.packages = [ pkgs.ptouch-cli ];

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
