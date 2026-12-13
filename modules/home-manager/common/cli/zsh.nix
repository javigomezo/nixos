{
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.zsh = moduleWithSystem ({self', ...}: {...}: {
    programs.zsh = {
      enable = true;
      enableGlobalCompInit = false;
    };
    environment.systemPackages = [self'.packages.myZsh];
  });

  perSystem = {
    pkgs,
    self',
    lib,
    ...
  }: {
    packages.myZsh = inputs.wrappers.wrappers.zsh.wrap {
      inherit pkgs;

      passthru.shellPath = "/bin/zsh";

      runtimePkgs = with pkgs; [
        eza
        duf
        bat
        fzf
        zoxide
        carapace
        nitch
        coreutils # dircolors
        self'.packages.myStarship
      ];

      zshAliases = {
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        cd = "z";
        df = "duf";
        ls = "eza --color=always --icons --group-directories-first";
        l = "ls";
        la = "ls -a";
        li = "ls -a | grep -i";
        ll = "ls -l";
        lla = "ls -lah";
        mkdir = "mkdir -p";
        # k = "kubectl";
        # kubechange = "kubectl config use-context ";
        # kubecontext = "kubectl config get-contexts";
        nvidia-smi = "watch -n 1 nvidia-smi";
      };

      zshrc.content = ''
        setopt extended_glob
        # --- fzf theme (nord) ---
        export FZF_DEFAULT_OPTS="--color bg:#2e3440,bg+:#3b4252,fg:#d8dee9,fg+:#eceff4,header:#81a1c1,hl:#81a1c1,hl+:#81a1c1,info:#ebcb8b,marker:#88c0d0,pointer:#88c0d0,prompt:#ebcb8b,spinner:#88c0d0"

        # --- history ---
        HISTFILE="''${XDG_CONFIG_HOME:-$HOME/.config}/zsh/.zsh_history"
        mkdir -p "''${HISTFILE:h}"
        HISTSIZE=50000
        SAVEHIST=50000
        setopt EXTENDED_HISTORY HIST_EXPIRE_DUPS_FIRST HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

        _zcache="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
        mkdir -p "$_zcache"

        # --- completion ---
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z} r:|=* l:|=* r:|=*'
        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
        autoload -U compinit
        if [[ -n $_zcache/zcompdump(#qN.mh+24) ]]; then
          compinit -d "$_zcache/zcompdump"
        else
          compinit -C -d "$_zcache/zcompdump"
        fi

        # --- integrations (cached; the key changes when the package changes) ---
        _cached_init() {  # usage: _cached_init key command...
          local f="$_zcache/$1.zsh"; shift
          [[ -s $f ]] || "$@" > "$f"
          source "$f"
        }
        _cached_init dircolors-${pkgs.coreutils.version} dircolors -b
        _cached_init fzf-${pkgs.fzf.version} fzf --zsh
        _cached_init zoxide-${pkgs.zoxide.version} zoxide init zsh
        export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense'
        _cached_init carapace-${pkgs.carapace.version} carapace _carapace zsh
        # Starship Prompt
        if [[ $TERM != dumb ]]; then
          eval "$(${lib.getExe self'.packages.myStarship} init zsh)"
        fi
        unset -f _cached_init
        unset _zcache

        # replaces the lib.mkIf config.programs.kitty.enable alias
        if [[ $TERM == xterm-kitty ]]; then
          alias ssh="kitty +kitten ssh"
        fi

        # --- plugins ---
        source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh

        if [[ $- == *i* ]]; then
          _nf="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh/nitch"
          if [[ -n $_nf(#qN.mm-60) ]]; then clear;cat "$_nf"; else clear;nitch | tee "$_nf"; fi
          unset _nf
        fi

        unsetopt extended_glob

        # must be sourced last
        source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
      '';
    };
  };
}
