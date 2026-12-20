{inputs, ...}: {
  flake.modules.homeManager.luciole = {
    lib,
    pkgs,
    ...
  }: {
    imports = [
      inputs.luciole.homeModules.default
    ];
    programs.luciole = {
      enable = true;
      settings = {
        browser = {
          view_mode = "grid";
          background_opacity = 0.82;
          always_show_tab_bar = false;
          thumbnail_policy = "all";
        };
      };
    };
    # xdg.portal = {
    #   extraPortals = lib.mkAfter [
    #     inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    #     pkgs.xdg-desktop-portal-gtk
    #   ];
    #   config.common = {
    #     # default = ["gtk"];
    #     "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
    #   };
    # };
  };
}
