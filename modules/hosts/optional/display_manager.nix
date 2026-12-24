{self, ...}: {
  flake.nixosModules.displayManager = {
    config,
    pkgs,
    ...
  }: {
    # programs = {
    #   hyprland = {
    #     enable = true;
    #     withUWSM = true;
    #   };
    # };

    services = {
      xserver = {
        enable = true;
        videoDrivers = ["nvidia"];
      };
      displayManager.noctalia-greeter = {
        enable = true;
        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
        };
        settings = {
          session.default = "Umbriel";
          user.default = "javier";

          output.scale = 1.0;
          appearance = {
            scheme = "Synced";
            theme_mode = "dark";
            password_style = "random";
            font_family = "Atkinson Hyperlegible Next";
            palette = {
              primary = "#81a1c1";
              on_primary = "#2e3440";
              secondary = "#b48ead";
              on_secondary = "#2e3440";
              tertiary = "#88c0d0";
              on_tertiary = "#2e3440";
              error = "#bf616a";
              on_error = "#2e3440";
              surface = "#2e3440";
              on_surface = "#e5e9f0";
              surface_variant = "#3b4252";
              on_surface_variant = "#d8dee9";
              outline = "#4c566a";
              shadow = "#2e3440";
              hover = "#88c0d0";
              on_hover = "#2e3440";
            };
            wallpaper = {
              path = "${self + "/modules/wallpapers/${config.my.vars.wallpaper}"}";
              fill_mode = "crop";
              blur = 0.3;
              tint = 0.1;
            };
          };

          keyboard = {
            layout = "es";
            options = "caps:super";
            numlock = false;
          };
          cursor.size = 24;
          idle.timeout = 300;
        };
      };
      # greetd = {
      #   enable = true;
      #   settings.initial_session = {
      #     user = "javier";
      #     # command = "uwsm start hyprland-uwsm.desktop";
      #     command = lib.getExe' config.programs.umbriel.package "start-umbriel";
      #   };
      #   settings.default_session = {
      #     command = "${lib.getExe pkgs.tuigreet} --time --cmd ${lib.getExe pkgs.zsh}"; # Shell only by default
      #   };
      # };
      # displayManager = {
      #   sessionPackages = [pkgs.hyprland];
      #   #defaultSession = "hyprland-uwsm";
      #   sddm = {
      #     enable = true;
      #     wayland.enable = true;
      #   };
      #   autoLogin = {
      #     enable = true;
      #     user = "javier";
      #   };
      # };
    };
    environment.systemPackages = [
      (pkgs.writeShellApplication {
        name = "launch-hyprland";
        text = ''
          systemctl --user stop graphical-session.target
          uwsm start hyprland-uwsm.desktop
        '';
      })
    ];
  };
}
