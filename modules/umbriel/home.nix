{
  flake.modules.homeManager.umbriel = {
    config,
    lib,
    pkgs,
    ...
  }: let
    monitors = config.my.monitors;
    primary = (lib.findFirst (m: m.primary) (lib.head monitors) monitors).name;

    mkOutput = m:
      lib.nameValuePair m.name (
        if !m.enabled
        then {enabled = false;}
        else
          {
            scale = 1.0;
            vrr = "always";
            workspace_axis = "horizontal";
            workspaces = "global";
          }
          // lib.optionalAttrs (!m.auto) {
            mode = "${toString m.width}x${toString m.height}@${toString m.refreshRate}";
            position = [m.x m.y];
          }
      );

    mkWorkspace = i: {
      name = toString i;
      home_output = primary;
      persistent = i <= 5;
    };
    # // lib.optionalAttrs (i == 4) {layout.mode = "scrolling";};

    gameMode = pkgs.writeShellApplication {
      name = "umbriel-game-mode";
      text = ''
        if [ "$(umbriel config get animation.enabled)" = "false" ]; then
          umbriel config unset --all
          exit
        fi
        umbriel config set animation.enabled false
        umbriel config set appearance.shadow.enabled false
        umbriel config set appearance.blur.enabled false
        umbriel config set appearance.border_width 1
        umbriel config set appearance.corner_radius 0
        umbriel config set layout.gap 0
        umbriel config set layout.struts '{ left = 0, right = 0, top = 0, bottom = 0 }'
      '';
    };

    screenshot = pkgs.writeShellApplication {
      name = "screenshot";
      runtimeInputs = with pkgs; [grim slurp wl-clipboard libnotify];
      text = ''
        if [ "''${1:-screen}" = area ]; then
          region=$(slurp) || exit 0
          grim -g "$region" - | wl-copy --type image/png
          notify-send "Screenshot" "Area copied to clipboard"
        else
          dir="''${XDG_PICTURES_DIR:-$HOME/Pictures}"
          mkdir -p "$dir"
          file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
          grim -c "$file"
          wl-copy --type image/png < "$file"
          notify-send "Screenshot" "Saved to $file"
        fi
      '';
    };
  in {
    xdg.configFile."umbriel/host.toml".source = (pkgs.formats.toml {}).generate "umbriel-host.toml" {
      output = lib.listToAttrs (map mkOutput monitors);
      workspace = map mkWorkspace (lib.range 1 9);
    };

    home.packages = [gameMode screenshot];

    home.sessionVariables = lib.filterAttrs (_: v: v != null) {
      MOZ_ENABLE_WAYLAND = "1";
      MOZ_USE_XINPUT2 = "1";
      NIXPKGS_ALLOW_UNFREE = "1";
      QT_QPA_PLATFORM = "wayland;xcb";
      LIBSEAT_BACKEND = "logind";
      FLAKE = "${config.home.homeDirectory}/nixos";
      NIXOS_OZONE_WL = "1";
      LIBVA_DRIVER_NAME = config.my.vars.libva_driver;
      __GL_VRR_ALLOWED = "0";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      GBM_BACKEND = config.my.vars.gbmBackend;
      __GLX_VENDOR_LIBRARY_NAME = config.my.vars.glVendor;
    };
  };
}
