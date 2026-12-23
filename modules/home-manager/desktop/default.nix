{
  self,
  inputs,
  ...
}: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    imports = with self.modules.homeManager; [
      cli
      monitors
      # noctalia
      luciole
      gtk
      cliphist
      kitty
      # uwsm
      hyprlock
      hypridle
      firefox
      # hyprland
      umbriel
    ];
    home.pointerCursor.enable = true;

    services.gnome-keyring.enable = true;

    home.packages =
      [
        inputs.bibata-modern-classic-hyprcursor.packages.${pkgs.stdenv.hostPlatform.system}.default
      ]
      ++ (with pkgs; [
        # Artcraft Suite
        deckcraft
        gridcraft
        pdfcraft
        photocraft
        wordcraft
        # bambu-studio
        discord
        ffmpeg
        foliate
        gamescope
        grimblast
        gparted
        # hyprpolkitagent
        hmcl
        # input-leap
        killall
        # koodo-reader
        libfido2
        libsecret
        # localsend
        mgba
        mpv
        # nanoboyadvance
        # mine.multiviewer-for-f1
        multiviewer-for-f1
        obsidian
        pavucontrol
        plex-desktop
        plezy
        # plexamp
        proton-vpn
        qimgv
        seahorse
        stable.qmk
        # teamspeak6-client
        unrar
        wtype
        wl-clipboard
        xarchiver
        thunar
        xwayland
        z-library-desktop
      ]);
  };
}
