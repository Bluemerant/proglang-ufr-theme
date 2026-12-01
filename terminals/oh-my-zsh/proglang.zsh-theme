# proglang.zsh-theme — Uni Freiburg prompt for oh-my-zsh.
# Uses the terminal ANSI palette, so it matches any Uni terminal scheme.

setopt prompt_subst

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats ' %F{magenta}(%b)%f'

PROMPT='
%F{green}%n%f@%F{blue}%m%f %F{yellow}%~%f${vcs_info_msg_0_}
%(?.%F{green}λ%f.%F{red}λ%f) '

RPROMPT='%F{cyan}%D{%H:%M}%f'
