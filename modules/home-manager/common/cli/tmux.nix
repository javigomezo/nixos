{
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.tmux = moduleWithSystem ({self', ...}: {...}: {
    programs.tmux = {
      enable = true;
      package = self'.packages.myTmux;
    };
  });
  perSystem = {pkgs, ...}: let
    u = cp: builtins.fromJSON ''"\u${cp}"'';

    c = {
      bg = "#2e3440";
      fg = "#eceff4";
      gray = "#4c566a";
      grayActive = "#616e88";
      red = "#bf616a";
      green = "#a3be8c";
      purple = "#b48ead";
      blue = "#81a1c1";
      orange = "#d08770";
    };

    capL = u "E0B6";
    capR = u "E0B4";
    block = u "2588";
    nbsp = u "00A0";
    zoom = "#{?window_zoomed_flag,(${u "EB81"}),}";
    clock = "󰃰";
    reset = "nobold,nounderscore,noitalics";

    # status pill: [accent icon box][gray text box] with rounded caps
    pill = accent: icon: text: "#[fg=${accent},bg=${c.bg},${reset}] ${capL}#[fg=${c.bg},bg=${accent},${reset}]${icon} #[fg=${c.fg},bg=${c.gray}] ${text}#[fg=${c.gray},bg=${c.bg},${reset}]${capR} ";

    # window tab: [name box][█][number box] with rounded caps
    tab = body: accent: numFg: extra: "#[fg=${body},bg=${c.bg},${reset}]${capL}#[fg=${c.fg},bg=${body}]#W${extra}#[fg=${accent},bg=${body},${reset}] ${block}#[fg=${numFg},bg=${accent}]#I#[fg=${accent},bg=${c.bg}]${capR}${nbsp}";

    prefixColor = "#{?client_prefix,${c.red},${c.green}}";
  in {
    packages.myTmux = inputs.wrappers.wrappers.tmux.wrap {
      inherit pkgs;

      terminal = "tmux-256color";
      clock24 = true;
      escapeTime = 50;
      historyLimit = 5000;
      mouse = true;
      baseIndex = 0;
      paneBaseIndex = 0;
      disableConfirmationPrompt = false;

      configAfter = ''
        set -g status-position top
        set-option -sa terminal-overrides ",xterm-256color:Tc"

        # Shortcuts to switch panes with vim keys
        bind -n M-j select-pane -D
        bind -n M-k select-pane -U
        bind -n M-h select-pane -L
        bind -n M-l select-pane -R

        # --- nord theme ---
        set -g status-style "fg=#e5e9f0,bg=${c.bg}"
        set -g status-left-length 100
        set -g status-right-length 100
        set -g status-justify left
        set -g message-style "fg=${c.fg},bg=#3b4252"
        set -g mode-style "fg=#d8dee9,bg=#3b4252"
        set -g pane-border-style "fg=#3b4252"
        set -g pane-active-border-style "fg=#d8dee9"

        set -g status-left "${pill prefixColor (u "E795") "#S"}"
        set -g status-right "${pill c.purple (u "F07B") "#{b:pane_current_path}"}${pill c.blue clock "%H:%M"}"

        setw -g window-status-format "${tab c.gray c.blue c.gray ""}"
        setw -g window-status-current-format "${tab c.grayActive c.orange c.bg zoom}"
        setw -g window-status-separator ""
        setw -g window-status-style "fg=#e5e9f0,bg=${c.bg}"
        setw -g window-status-current-style "fg=#ebcb8b,bg=${c.bg}"
        setw -g window-status-activity-style "fg=#e5e9f0,bg=${c.bg}"
        setw -g window-status-bell-style "fg=${c.bg},bg=${c.red}"
      '';
    };
  };
}
