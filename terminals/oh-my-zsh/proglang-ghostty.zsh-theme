# proglang-ghostty.zsh-theme — explicit Uni Freiburg prompt for oh-my-zsh.
#
# Unlike proglang.zsh-theme, this variant uses 24-bit Uni colours instead of
# terminal ANSI colours, so it keeps its look even when the Ghostty theme uses
# a different palette. It picks Uni Dark or Uni Light automatically.
#
# Override the detection with:
#   PROGLANG_GHOSTTY_MODE=dark   # or light

setopt prompt_subst

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd _proglang_ghostty_colors
add-zsh-hook precmd vcs_info
add-zsh-hook precmd _proglang_ghostty_prompt

_proglang_ghostty_mode() {
    local mode="${PROGLANG_GHOSTTY_MODE:-}"
    case "${mode:l}" in
        dark | light)
            print -r -- "${mode:l}"
            return
            ;;
    esac

    if [[ -n "${COLORFGBG:-}" ]]; then
        local background="${COLORFGBG##*;}"
        if [[ "$background" =~ '^[0-9]+$' ]]; then
            if ((background >= 8)); then
                print light
            else
                print dark
            fi
            return
        fi
    fi

    if [[ "$OSTYPE" == darwin* ]] && command -v defaults >/dev/null 2>&1; then
        if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]]; then
            print dark
        else
            print light
        fi
        return
    fi

    print dark
}

_proglang_ghostty_colors() {
    if [[ "$(_proglang_ghostty_mode)" == light ]]; then
        typeset -g _pg_user='#005f4d'
        typeset -g _pg_host='#00004a'
        typeset -g _pg_path='#8f6b30'
        typeset -g _pg_git='#9d00ec'
        typeset -g _pg_ok='#005f4d'
        typeset -g _pg_error='#b52731'
        typeset -g _pg_time='#0969da'
        typeset -g _pg_sep='#5D6BAD'
    else
        typeset -g _pg_user='#00a082'
        typeset -g _pg_host='#868DC2'
        typeset -g _pg_path='#f6f1e3'
        typeset -g _pg_git='#f5c2ed'
        typeset -g _pg_ok='#00a082'
        typeset -g _pg_error='#ff5252'
        typeset -g _pg_time='#40c4ff'
        typeset -g _pg_sep='#868DC2'
    fi

    zstyle ':vcs_info:git:*' formats " %F{$_pg_git}(%b)%f"
}

_proglang_ghostty_prompt() {
    PROMPT="
%F{$_pg_user}%n%f%F{$_pg_sep}@%f%F{$_pg_host}%m%f %F{$_pg_path}%~%f\${vcs_info_msg_0_}
%(?.%F{$_pg_ok}λ%f.%F{$_pg_error}λ%f) "
    RPROMPT="%F{$_pg_time}%D{%H:%M}%f"
}

_proglang_ghostty_colors
_proglang_ghostty_prompt
