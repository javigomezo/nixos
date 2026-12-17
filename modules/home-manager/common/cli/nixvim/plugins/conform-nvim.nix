{
  flake.modules.homeManager.nixvim = {pkgs, ...}: {
    programs.ruff = {
      enable = true;
      settings = {
        line-length = 88;
        lint.preview = true;
        format.preview = true;
      };
    };
    programs.nixvim.extraPackages = with pkgs; [alejandra];
    programs.nixvim.plugins.conform-nvim = {
      enable = true;
      lazyLoad.settings = {
        cmd = ["ConformInfo"];
        event = ["BufReadPost" "BufNewFile"];
      };
      settings = {
        format_on_save = {
          timeout_ms = 500;
          lsp_format = "fallback";
        };
        formatters_by_ft = {
          lua = ["stylua"];
          nix = ["alejandra"];
          python = ["ruff_fix" "ruff_format" "ruff_organize_imports"];
          #python = ["isort" "black"];
          # javascript = [["prettierd" "prettier"]];
          "_" = ["trim_whitespace"];
        };
      };
    };
  };
}
