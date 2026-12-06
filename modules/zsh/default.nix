{
  config,
  lib,
  pkgs,
  ...
}:
let
  mainUser = "makefu";
in
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    # keep the former home-manager history file location
    histFile = "~/.config/zsh/.zsh_history";
    histSize = 900001;

    # semantics of the former home-manager zsh history settings
    setOptions = [
      "EXTENDED_HISTORY"
      "HIST_IGNORE_ALL_DUPS"
      "HIST_IGNORE_SPACE"
      "HIST_FIND_NO_DUPS"
      "SHARE_HISTORY"
      "HIST_FCNTL_LOCK"
      "NO_APPEND_HISTORY"
    ];

    promptInit = ''
      RPROMPT=""
      autoload colors && colors
      case $UID in
         0) PROMPT="%{$fg[red]%}%~%{$reset_color%} " ;;
      9001) PROMPT="%{$fg[green]%}%~%{$reset_color%} " ;;
         *) PROMPT="%{$fg[yellow]%}%n %{$fg[green]%}%~%{$reset_color%} " ;;
      esac
      if test -n "$SSH_CLIENT"; then
        PROMPT="%{$fg[magenta]%}%m $PROMPT"
      fi
    '';

    interactiveShellInit = ''
      bindkey -e
      zle -N edit-command-line
      # ctrl-x ctrl-e
      bindkey '^xe' edit-command-line
      bindkey '^x^e' edit-command-line
      # shift-tab
      bindkey '^[[Z' reverse-menu-complete
      bindkey "\e[3~" delete-char
      zstyle ':completion:*' menu select

      # completion for pass-based helpers (pass not installed; harmless)
      compdef _pass brain
      zstyle ':completion::complete:brain::' prefix "$HOME/brain"
      compdef _pass secrets
      zstyle ':completion::complete:secrets::' prefix "$HOME/.secrets-pass/"
    '';

    # additive to environment.shellAliases (core.nix), which the zsh module
    # uses as default but an explicit assignment would replace
    shellAliases = (config.environment.shellAliases or { }) // {
      cat = "bat --style=header,snip";
      catn = "${pkgs.coreutils}/bin/cat";
      ncat = "${pkgs.coreutils}/bin/cat";
      mirage = "sxiv"; # dead: no gui package set installed
      t = "task"; # dead: task not installed
      xo = "mimeopen"; # dead: mimeopen not installed
    };
  };

  # per-user env vars from the former home-manager zsh module;
  # /etc/profile + /etc/zshenv give them to all interactive shells
  environment.sessionVariables = {
    TERM = "xterm";
    LS_COLORS = ":di=1;31:";
    # EDITOR is set system-wide via environment.variables (minimal.nix)
  };

  # replaces programs.direnv{,.nix-direnv,.enableZshIntegration} from the
  # former home-manager modules
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  users.users.${mainUser} = {
    shell = "/run/current-system/sw/bin/zsh";
    packages = with pkgs; [
      nix-zsh-completions
      # former home.packages of the home-manager zsh module
      bat
    ];
  };
}
