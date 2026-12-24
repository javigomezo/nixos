{
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.umbriel = moduleWithSystem ({self', ...}: {
    programs.umbriel = {
      enable = true;
      package = self'.packages.myUmbriel;
    };
  });

  perSystem = {
    lib,
    pkgs,
    ...
  }: let
    once = action: {
      inherit action;
      repeat = false;
    };
    spawn = cmd: once "spawn ${cmd}";

    workspaces = map toString (lib.range 1 9);

    keybinds =
      {
        "Mod+Return" = spawn "kitty";
        "Mod+Space" = once "window-toggle-fullscreen";
        "Mod+C" = once "window-close";
        "Mod+D" = spawn "discord";
        "Mod+F" = spawn "firefox";
        "Mod+Shift+F" = spawn "env TZ=UTC firefox --private-window";
        "Mod+G" = spawn "umbriel-game-mode";
        "Mod+J" = once "layout-toggle-split";
        "Mod+L" = spawn "noctalia msg session lock";
        "Mod+M" = spawn "noctalia msg panel-toggle session";
        "Mod+Shift+M" = once "session-quit skip-confirmation";
        "Mod+O" = spawn "obsidian --ozone-platform=wayland --enable-features=UseOzonePlatform,WaylandLinuxDrmSyncobj";
        "Mod+P" = spawn "plezy";
        "Mod+R" = spawn "noctalia msg panel-toggle launcher";
        "Mod+S" = spawn "screenshot screen";
        "Mod+Shift+S" = spawn "screenshot area";
        "Mod+T" = spawn "thunar";
        "Mod+V" = spawn "noctalia msg panel-toggle clipboard";
        "Mod+Shift+V" = once "window-toggle-floating";
        "Mod+W" = spawn "systemctl --user restart noctalia.service";

        "Mod+WheelUp" = {
          action = "workspace-next";
          cooldown_ms = 150;
        };
        "Mod+WheelDown" = {
          action = "workspace-previous";
          cooldown_ms = 150;
        };
        "Mod+Right" = once "workspace-next";
        "Mod+Left" = once "workspace-previous";

        "Alt+H" = once "window-focus-left";
        "Alt+L" = once "window-focus-right";
        "Alt+K" = once "window-focus-up";
        "Alt+J" = once "window-focus-down";

        "XF86MonBrightnessUp" = spawn "brightnessctl set 5%+";
        "XF86MonBrightnessDown" = spawn "brightnessctl set 5%-";
        "XF86AudioRaiseVolume" = spawn "noctalia msg volume-up";
        "XF86AudioLowerVolume" = spawn "noctalia msg volume-down";
        "XF86AudioMute" = spawn "wpctl set-mute @DEFAULT_SINK@ toggle";
        "XF86AudioMicMute" = spawn "wpctl set-mute @DEFAULT_SOURCE@ toggle";
      }
      // lib.listToAttrs (lib.concatMap (n: [
          (lib.nameValuePair "Mod+${n}" (once "workspace-switch ${n}"))
          (lib.nameValuePair "Mod+Shift+${n}" (once "window-move-to-workspace ${n}"))
        ])
        workspaces);

    float = match: {
      inherit match;
      default_floating = true;
    };
  in {
    packages.myUmbriel = inputs.wrappers.wrappers.umbriel.wrap {
      inherit pkgs;

      # Per-host settings (monitors, workspaces), written by home-manager
      includeOptional = ["~/.config/umbriel/host.toml"];

      settings = {
        general = {
          # autostart = ["sleep 1 && noctalia msg session lock"];
          show_cheatsheet = false;
        };

        input = {
          keyboard = {
            layout = "es";
            options = "caps:super";
            numlock_toggle = false;
          };
          focus.follows_mouse = "sloppy";
          mouse.sensitivity = 0.3;
          touchpad = {
            sensitivity = 0.3;
            scroll_factor = 0.5;
            natural_scroll = false;
            click_method = "button_areas";
            tap = true;
            gestures.four_finger = {
              up = "workspaces";
              down = "workspaces";
              left = "workspaces";
              right = "workspaces";
            };
          };
          cursor = {
            theme = "Bibata-Modern-Classic";
            size = 24;
            follows_focus = true;
          };
        };

        layout = {
          mode = "dwindle";
          # 6px between windows, 5px to the screen edge
          gap = 6;
          struts = {
            left = -1;
            right = -1;
            top = -1;
            bottom = -1;
          };
          dwindle.preserve_split = true;
          dwindle.new_toward_cursor = true;
          scrolling.default_extent_fraction = 0.9;
        };

        appearance = {
          opaque_fullscreen = false;
          border_width = 2;
          corner_radius = 8;
          blur = {
            enabled = true;
            radius = 5;
            passes = 2;
          };
          shadow.enabled = true;
        };
        colors.border = {
          focused = "#81a1c1";
          unfocused = "#4c566a";
        };

        animation = {
          windows_in = {
            curve = "spring:1,1300";
          };
        };

        inherit keybinds;

        window_rule =
          [{blur = true;}]
          ++ map (c: float {app_id = "^${c}";}) [
            "file_progress"
            "confirm"
            "dialog"
            "download"
            "notification"
            "error"
            "splash"
            "confirmreset"
          ]
          ++ map (t: float {title = t;}) [
            "Open File"
            "branchdialog"
            "file-roller"
            "^Media viewer"
            "^Control de volumen"
            "^Picture-in-Picture"
            "^Authentication Required"
          ]
          ++ [
            {
              match.title = "^Control de volumen";
              default_floating_size_px = {
                width = 800;
                height = 600;
              };
            }
            {
              match.app_id = "^md[.]obsidian[.]Obsidian$";
              default_workspace = "5";
              opacity = 0.92;
            }
            {
              match.app_id = "^[Tt]hunar";
              opacity = 0.82;
            }
            {
              match.is_floating = true;
              border_width = 0;
            }
            # replaces scrolling:fullscreen_on_one_column
            # {
            #   match.is_alone = true;
            #   default_maximize = true;
            # }
          ];

        layer_rule = [
          {
            match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
            blur = true;
            blur_popups = true;
            blur_ignore_alpha = 0.5;
          }
          {
            match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd|window-switcher)$";
            blur_optimized = false;
          }
        ];
      };
    };
  };
}
