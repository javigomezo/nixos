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
    # same source as the stylix module, so the two can't drift apart
    noctalia = self'.packages.myNoctalia.wrap {
      settings.wallpaper.default.path =
        self + "/modules/wallpapers/${config.my.vars.wallpaper}";
    };
  in {
    environment.systemPackages = [noctalia];

    # replaces programs.noctalia.systemd.enable
    systemd.user.services.noctalia = {
      description = "Noctalia shell";
      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      after = ["graphical-session.target"];
      serviceConfig = {
        ExecStart = lib.getExe noctalia;
        Restart = "on-failure";
      };
    };
  });

  perSystem = {pkgs, ...}: let
    # bundle the font so the host doesn't need it installed
    fontsConf = pkgs.writeText "noctalia-fonts.conf" ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
      <fontconfig>
        <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
        <dir>${pkgs.atkinson-hyperlegible-next}/share/fonts</dir>
      </fontconfig>
    '';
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

        theme.templates.builtin_ids = ["luciole"];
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
    };
  };
}
