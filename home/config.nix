{
  config,
  pkgs,
  lib,
  ...
}:

let
  # copyous = pkgs.gnomeExtensions.copyous;
  vicinaeExtension = pkgs.gnomeExtensions.vicinae;
in
{
  options.my.desktop.wallpaper = lib.mkOption {
    type = lib.types.path;
    description = "desktop wallpaper";
  };

  options.my.desktop.unblank = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "keep the screen on while locked (unblank extension)";
  };

  options.my.desktop.lockscreenFingerprint = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "start fingerprint auth as soon as the screen locks (lockscreen-fingerprint extension)";
  };

  options.my.desktop.multiMonitorBar = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "show the top bar on secondary monitors (multi-monitor-bar extension)";
  };

  config = {
    programs.obsidian = {
      enable = true;
      cli.enable = true;
      defaultSettings.themes.AnuPpuccin.enable = true;
      defaultSettings.communityPlugins = {
        obsidian-livesync.enable = true;
        obsidian-style-settings.enable = true;
      };
    };

    # hide nvim.desktop
    xdg.desktopEntries."nvim" = {
      name = "Neovim";
      noDisplay = true;
    };

    xdg.autostart = {
      enable = true;
      entries = [ "${pkgs.beeper}/share/applications/beepertexts.desktop" ];
    };

    programs.ghostty = {
      enable = true;
      enableFishIntegration = true;
      settings = {
        font-family = "JetBrainsMono Nerd Font";
        font-size = 11;
        maximize = true;

        keybind = [
          "ctrl+alt+w=close_surface"
          "ctrl+alt+h=goto_split:left"
          "ctrl+alt+j=goto_split:down"
          "ctrl+alt+k=goto_split:up"
          "ctrl+alt+l=goto_split:right"
        ];
      };
    };

    home.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      # copyous
      vicinaeExtension
      claude-agent-acp
      # gui password prompt for rbw
      pinentry-gnome3
    ]
    ++ lib.optional config.my.desktop.lockscreenFingerprint pkgs.lockscreen-fingerprint;

    fonts.fontconfig.enable = true;

    programs.vicinae = {
      enable = true;
      systemd.enable = true;
      mutableSettings = true;
    };

    programs.zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;
      nativeMessagingHosts = [
        (pkgs.writeTextDir "lib/mozilla/native-messaging-hosts/com.vicinae.vicinae.json" (
          builtins.toJSON {
            name = "com.vicinae.vicinae";
            description = "Vicinae Native Messaging Host";
            path = "${config.programs.vicinae.package}/libexec/vicinae/vicinae-browser-link";
            type = "stdio";
            allowed_extensions = [ "firefox@vicinae.com" ];
          }
        ))
      ];
    };

    dconf.settings = {
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = [
          # copyous.extensionUuid
          vicinaeExtension.extensionUuid
          pkgs.gnomeExtensions.gsconnect.extensionUuid
        ]
        ++ lib.optional config.my.desktop.unblank pkgs.gnomeExtensions.unblank.extensionUuid
        ++ lib.optional config.my.desktop.lockscreenFingerprint pkgs.lockscreen-fingerprint.extensionUuid
        ++ lib.optional config.my.desktop.multiMonitorBar pkgs.gnomeExtensions.multi-monitor-bar.extensionUuid;
        favorite-apps = [
          "zen-twilight.desktop"
          "com.mitchellh.ghostty.desktop"
        ];
      };

      "org/gnome/desktop/wm/keybindings" = {
        switch-windows = [ "<Alt>Tab" ];
        switch-windows-backward = [ "<Shift><Alt>Tab" ];
        switch-applications = lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
        switch-applications-backward = lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
        # free <Alt>space for vicinae - nvm
        # activate-window-menu = lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
      };

      # "org/gnome/shell/extensions/copyous" = {
      #   open-clipboard-dialog-shortcut = [ "<Super>v" ];
      #   toggle-incognito-mode-shortcut = [ "<Control><Super>v" ];
      #   database-backend = "json";
      # };

      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        clock-show-weekday = true;
        show-battery-percentage = true;
      };

      "org/gnome/desktop/input-sources".sources = with lib.hm.gvariant; [
        (mkTuple [ "xkb" "us" ])
        (mkTuple [ "ibus" "libpinyin" ])
        # mozc-jp starts in direct (latin) mode; mozc-on starts in hiragana
        (mkTuple [ "ibus" "mozc-on" ])
      ];

      "org/gnome/desktop/calendar".show-weekdate = true;
      "org/gnome/desktop/datetime".automatic-timezone = true;
      "org/gnome/system/location".enabled = true;

      "org/gnome/desktop/background" = {
        color-shading-type = "solid";
        picture-options = "zoom";
        picture-uri = "file://${config.my.desktop.wallpaper}";
        picture-uri-dark = "file://${config.my.desktop.wallpaper}";
      };

      "org/gnome/settings-daemon/plugins/color" = {
        night-light-enabled = true;
        night-light-schedule-from = 20.0;
        night-light-schedule-to = 6.0;
      };

      "org/gnome/desktop/wm/keybindings".close = [
        "<Super>q"
        "<Alt>F4"
      ];

      "org/gnome/shell/keybindings" = {
        toggle-message-tray = [ "<Super>z" ];
        show-screenshot-ui = [
          "Print"
          "<Super><Shift>s"
        ];
      };

      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/"
        ];
        www = [ "<Super>w" ];
        home = [ "<Super>e" ];
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        name = "Open terminal";
        command = "ghostty";
        binding = "<Super>t";
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
        name = "Vicinae";
        command = "vicinae toggle";
        binding = "<Super>r";
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2" = {
        name = "Vicinae clipboard history";
        command = "vicinae deeplink vicinae://launch/clipboard/history";
        binding = "<Super>v";
      };
    };
  };
}
