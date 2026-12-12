{
  config,
  pkgs,
  ...
}:

{
  services.xserver.enable = true;
  services.xserver.excludePackages = with pkgs; [ xterm ];
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [
      libpinyin
      mozc
    ];
  };

  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.gnome.core-apps.enable = false;
  services.desktopManager.gnome.sessionPath = [ pkgs.gdm ];

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
  ];

  catppuccin = {
    enable = true;
    autoEnable = true;
  };

  # for nautlus-python for hylki
  environment.sessionVariables.NAUTILUS_4_EXTENSION_DIR = "${config.system.path}/lib/nautilus/extensions-4";

  environment.systemPackages = with pkgs; [
    # gnome core
    gnome-console
    nautilus
    nautilus-python
    gnome-calculator
    gnome-calendar
    gnome-system-monitor
    gnome-disk-utility
    gnome-logs
    loupe
    papers
    showtime
    snapshot
    baobab

    # polkit only reads actions from the system profile (i think)
    bitwarden-desktop
  ];
}
