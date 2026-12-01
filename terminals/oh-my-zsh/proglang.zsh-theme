# proglang.zsh-theme — Uni Freiburg prompt for oh-my-zsh.
# Uses the terminal ANSI palette, so it matches any Uni terminal scheme.

setopt prompt_subst

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats ' %F{13}(%b)%f'

PROMPT='
%F{10}%n%f@%F{4}%m%f %F{11}%~%f${vcs_info_msg_0_}
%(?.%F{10}λ%f.%F{9}λ%f) '

RPROMPT='%F{6}%D{%H:%M}%f'
