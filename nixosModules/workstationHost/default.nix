{
  config,
  lib,
  pkgs,
  nixvim,
  ...
}:
with lib;
let
  cfg = config.myNixosModules.workstationHost;
in
{
  options.myNixosModules.workstationHost = {
    enable = mkEnableOption "Enable workstation Module";
  };
  config = mkIf cfg.enable {

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.backupFileExtension = "backup";
    home-manager.extraSpecialArgs = {
      nixvimModule = nixvim.homeManagerModules.nixvim;
    };

    environment.systemPackages = with pkgs; [
      greetd.tuigreet
    ];

    services.greetd = {
      enable = true;
      vt = 1;
      settings = {
        default_session = {
          command = "${pkgs.greetd.tuigreet}/bin/tuigreet -t -r --remember-session -s ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --asterisks --asterisks-char ●";
          user = "greeter";
        };
      };
    };

    programs = {
      hyprland = {
        enable = true;
        withUWSM = true;
      };
    };
    services.dbus.implementation = "broker";
    programs.waybar.enable = true;
    home-manager.users.martin = { config, osConfig, lib, pkgs, nixvimModule, ... }:
    {
      imports = [
        nixvimModule
      ];
      programs.nixvim = {
        enable = true;
        defaultEditor = true;
        vimdiffAlias = true;
        viAlias = true;
        vimAlias = true;
        colorschemes.base16 = {
          enable = true;
          colorscheme = "gruvbox-dark-medium";
        };
        plugins = {
          lualine = {
            enable = true;
          };
          zk = {
            enable = true;
          };
          which-key = {
            enable = true;
          };
          fzf-lua.enable = true;
          lazygit.enable = true;
        };
      };
      programs.fzf = {
        enable = true;
        enableBashIntegration = true;
      };
      programs.lazygit = {
        enable = true;
      };
      programs.qutebrowser = {
        enable = true;
      };
      programs.lf = {
        enable = true;
      };
      programs.firefox = {
        enable = true;

      };
      programs.alacritty = {
        enable = true;
        settings = {};
      };
      wayland.windowManager.hyprland = {
        enable = true;
        settings = {
          "$mod" = "SUPER";
          "$terminal" = "alacritty";
          "$launcher" = "rofi -show drun";
          animations = {
            enabled = false;
          };
          general = {
            border_size = 2;
            gaps_in = 0;
            gaps_out = 0;
            layout = "dwindle";
          };
          decoration = {
            rounding = 0;
            blur = {
              enabled = false;
            };
          };
          input = {
            kb_options = "ctrl:nocaps";
          };
          misc = {
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
            force_default_wallpaper = 0;
          };
          debug = {
            disable_logs = false;
            enable_stdout_logs = false;
          };
          env = [
            "NIXOS_OZONE_WL,1"
          ];
          bind = [
            "$mod, Return, exec, $terminal"
            "$mod, Space, exec, $launcher"
            "$mod, Q, killactive"
            "$mod, F, togglefloating"
            "$mod SHIFT, F, fullscreen"
            "$mod, H, movefocus, l"
            "$mod, L, movefocus, r"
            "$mod, K, movefocus, u"
            "$mod, J, movefocus, d"
            "$mod, 1, workspace, 1"
            "$mod, 2, workspace, 2"
            "$mod, 3, workspace, 3"
            "$mod, 4, workspace, 4"
            "$mod, 5, workspace, 5"
            "$mod, 6, workspace, 6"
            "$mod, 7, workspace, 7"
            "$mod, 8, workspace, 8"
            "$mod, 9, workspace, 9"
            "$mod, 0, workspace, 10"
            "$mod SHIFT, 1, movetoworkspace, 1"
            "$mod SHIFT, 2, movetoworkspace, 2"
            "$mod SHIFT, 3, movetoworkspace, 3"
            "$mod SHIFT, 4, movetoworkspace, 4"
            "$mod SHIFT, 5, movetoworkspace, 5"
            "$mod SHIFT, 6, movetoworkspace, 6"
            "$mod SHIFT, 7, movetoworkspace, 7"
            "$mod SHIFT, 8, movetoworkspace, 8"
            "$mod SHIFT, 9, movetoworkspace, 9"
            "$mod SHIFT, 0, movetoworkspace, 10"
            "$mod SHIFT, j, workspace, e-1"
            "$mod SHIFT, k, workspace, e+1"
            "$mod SHIFT, h, movetoworkspace, e-1"
            "$mod SHIFT, l, movetoworkspace, e+1"
            ",Print,exec,grim"
            "$mod SHIFT, X, exit"
          ];
          bindr = [
            "$mod, TAB, cyclenext, prev"
            "$mod, grave, workspace, previous"
          ];
          binde = [
            ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"
            ", XF86AudioLowerVolume, exec, wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-"
            ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
            ", XF86MonBrightnessUp, exec, brightnessctl s +10%"
            ", XF86MonBrightnessDown, exec, brightnessctl s 10%-"
          ];
          bindm = [
            "$mod,mouse:272,movewindow"
            "$mod,mouse:273,resizewindow"
          ];
          monitor = [
            ",preferred,auto,1"
          ];
        };
      };
      programs.waybar = {
        enable = true;
        settings = {
          mainBar = {
            layer = "top";
            position = "top";
            modules-left = [
              "hyprland/workspaces"
            ];
            modules-center = [
              "hyprland/window"
            ];
            modules-right = [
              "tray"
              "pulseaudio"
              "network"
              "battery"
              "clock"
            ];
            "hyprland/workspaces" = {
              "active-only" = false;
              "persistent-workspaces" = {
                "*" = 5;
              };
            };
          };
        };
      };
      services.mako = {
        enable = true;
      };
      home.packages = with pkgs; [
        libsForQt5.polkit-kde-agent
        libsForQt5.qt5.qtwayland
        qt6.qtwayland
        xdg-desktop-portal
        xdg-desktop-portal-hyprland
        xdg-desktop-portal-gtk
        libnotify
        workstyle
        grim
        brightnessctl
        workstyle
        rofi-wayland
        wl-clipboard
      ];
      services.wlsunset = {
        enable = true;
        latitude = "-34.60";
        longitude = "-58.38";
      };
      home.stateVersion = osConfig.system.stateVersion;
    };
  };
}
