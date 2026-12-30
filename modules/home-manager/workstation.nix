{self, ...}: {
  flake.modules.homeManager.workstationConfig = {pkgs, ...}: {
    imports = [
      self.modules.homeManager.desktop
    ];

    fonts.fontconfig.enable = true;
    xdg.enable = true;
    xsession.enable = true;

    my = {
      vars = {
        wallpaper = "space.png";
        libva_driver = "nvidia";
        glVendor = "nvidia";
        gbmBackend = "nvidia-drm";
      };
      stylix = {
        desktop = true;
      };
      monitors = [
        {
          enabled = true;
          primary = true;
          name = "DP-1";
          width = 2560;
          height = 1080;
          refreshRate = 60;
          x = 0;
        }
      ];
    };
    # home.packages = with pkgs; [
    #   solaar
    # ];
    # home.sessionVariables = {
    #   LIBVA_DRIVER_NAME = "nvidia";
    #   GBM_BACKEND = "nvidia-drm";
    #   __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    # };

    # You can update home Manager without changing this value. See
    # the home Manager release notes for a list of state version
    # changes in each release.
    home.stateVersion = "23.05";
  };
}
