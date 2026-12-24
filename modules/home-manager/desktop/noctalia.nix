{
  self,
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.noctalia = moduleWithSystem ({self', ...}: {
    config,
    lib,
    ...
  }: let
    noctalia = self'.packages.myNoctalia.wrap {
      settings.wallpaper.default.path =
        self + "/modules/wallpapers/${config.my.vars.wallpaper}";
    };
  in {
    environment.systemPackages = [noctalia];

    systemd.user.services.noctalia = {
      description = "Noctalia shell";
      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      after = ["graphical-session.target"];
      enableDefaultPath = false;
      serviceConfig = {
        ExecStart = lib.getExe noctalia;
        Restart = "on-failure";
      };
    };
  });

  perSystem = {pkgs, ...}: let
    fontsConf = pkgs.writeText "noctalia-fonts.conf" ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
      <fontconfig>
        <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
        <dir>${pkgs.atkinson-hyperlegible-next}/share/fonts</dir>
      </fontconfig>
    '';
    # base16 Nord
    c = {
      base00 = "#2e3440";
      base01 = "#3b4252";
      base02 = "#434c5e";
      base03 = "#4c566a";
      base04 = "#d8dee9";
      base05 = "#e5e9f0";
      base06 = "#eceff4";
      base07 = "#8fbcbb";
      base08 = "#bf616a";
      base09 = "#d08770";
      base0A = "#ebcb8b";
      base0B = "#a3be8c";
      base0C = "#88c0d0";
      base0D = "#81a1c1";
      base0E = "#b48ead";
      base0F = "#5e81ac";
    };
  in {
    packages.myNoctalia = inputs.wrappers.wrappers.noctalia.wrap {
      inherit pkgs;

      env.FONTCONFIG_FILE = "${fontsConf}";

      settings = {
        audio.enable_sounds = false;

        shell = {
          launch_apps_as_systemd_services = true;
          font_family = "Atkinson Hyperlegible Next SemiBold";
          lang = "es";
          password_style = "random";
          polkit_agent = true;
          settings_show_advanced = true;
          panel = {
            floating_layer = "top";
            control_center_placement = "floating";
            open_near_click_control_center = true;
            session_placement = "floating";
          };
        };

        idle = {
          behavior_order = ["lock" "screen-off" "suspend"];
          pre_action_fade_seconds = 2.0;

          behavior = {
            lock = {
              enabled = true;
              timeout = 300;
              action = "lock";
            };

            screen-off = {
              enabled = true;
              timeout = 360;
              action = "screen_off";
            };

            suspend = {
              enabled = true;
              timeout = 600;
              action = "lock_and_suspend";
            };
          };
        };

        theme = {
          source = "custom";
          custom_palette = "custom";
          mode = "dark";
          templates.builtin_ids = ["luciole"];
        };
        dock.enabled = false;

        bar.widgets.enabled = false;
        bar.main = {
          background_opacity = 0;
          capsule = true;
          contact_shadow = true;
          margin_edge = 2;
          margin_ends = 2;
          padding = 6;
          start = ["workspaces"];
          center = ["group:date_group"];
          end = ["notifications" "volume" "group:wireless_group" "battery" "tray" "control-center"];
          capsule_group = [
            {
              id = "date_group";
              fill = "surface_container";
              members = ["clock" "weather"];
            }
            {
              id = "wireless_group";
              fill = "surface_container";
              members = ["network" "bluetooth"];
            }
          ];
        };

        widget = {
          workspaces = {
            show_labels = false;
            empty_color = "tertiary";
            occupied_color = "tertiary";
          };
          clock.format = "{:%H:%M, %a %d %b}";
        };

        hooks.session_unlocked = "sudo systemctl restart logid";
      };
      # Nord Theme
      colors.dark = {
        mPrimary = c.base0D;
        mOnPrimary = c.base00;
        mSecondary = c.base0E;
        mOnSecondary = c.base00;
        mTertiary = c.base0C;
        mOnTertiary = c.base00;
        mError = c.base08;
        mOnError = c.base00;
        mSurface = c.base00;
        mOnSurface = c.base05;
        mHover = c.base0C;
        mOnHover = c.base00;
        mSurfaceVariant = c.base01;
        mOnSurfaceVariant = c.base04;
        mOutline = c.base03;
        mShadow = c.base00;

        terminal = {
          foreground = c.base05;
          background = c.base00;
          cursor = c.base05;
          cursorText = c.base00;
          selectionFg = c.base05;
          selectionBg = c.base02;
          normal = {
            black = c.base00;
            red = c.base08;
            green = c.base0B;
            yellow = c.base0A;
            blue = c.base0D;
            magenta = c.base0E;
            cyan = c.base0C;
            white = c.base05;
          };
          bright = {
            black = c.base03;
            red = c.base08;
            green = c.base0B;
            yellow = c.base0A;
            blue = c.base0D;
            magenta = c.base0E;
            cyan = c.base0C;
            white = c.base07;
          };
        };
      };
    };
  };
}
