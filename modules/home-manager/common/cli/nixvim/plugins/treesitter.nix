{
  flake.modules.homeManager.nixvim = {config, ...}: {
    programs.nixvim.plugins = {
      treesitter = {
        enable = true;
        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          nix
          lua
          python
          bash
          json
          yaml
          toml
          markdown
          markdown_inline
          dockerfile
          regex
          vim
          vimdoc
          comment
        ];
        lazyLoad.settings.event = [
          "BufReadPost"
          "BufNewFile"
          "DeferredUIEnter"
        ];
        settings = {
          indent.enable = true;
          highlight.enable = true;
        };
        folding.enable = false;
        nixvimInjections = true;
      };
      treesitter-context = {
        enable = true;
        lazyLoad.settings.event = ["BufReadPost" "BufNewFile"];
      };
    };
    programs.nixvim.plugins.ts-context-commentstring = {
      enable = false;
      disableAutoInitialization = false;
    };
  };
}
