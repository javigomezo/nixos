{
  flake.modules.homeManager.nixvim = {
    programs.nixvim = {
      plugins.lspconfig.enable = true;

      lsp = {
        inlayHints.enable = true;

        servers = {
          "*".config.capabilities.__raw = ''
            require("blink.cmp").get_lsp_capabilities()
          '';

          lua_ls = {
            enable = true;
            config.settings.Lua = {
              codeLens.enable = true;
              hint = {
                enable = true;
                semicolon = "Disable";
              };
            };
          };
          pyright.enable = true;
          nixd.enable = true;
        };
      };
    };
  };
}
