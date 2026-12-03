PROMPT=''
if [[ -n ${SSH_CONNECTION:-} ]]; then
  PROMPT='%F{#c678dd}[SSH]%f '
elif [[ -n ${REX_BLOCK:-} && $OSTYPE != darwin* ]]; then
  # Rex remote host: the remote Rex server starts the shell, not sshd, so
  # SSH_CONNECTION is unset. Rex only runs as a client on the Mac.
  PROMPT='%F{#c678dd}[REX]%f '
fi
PROMPT+='%{$fg[cyan]%}%n@%m%{$reset_color%} %(?:%{$fg[green]%}%2~:%{$fg[red]%}%2~)'
PROMPT+=' $(git_prompt_info)'
PROMPT+=$'\n'
PROMPT+="%(?:%{$fg_bold[green]%}%1{➜%} :%{$fg_bold[red]%}%1{➜%} )%{$reset_color%}"

ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg_bold[blue]%}git:(%{$fg[red]%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%} "
ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[blue]%}) %{$fg[yellow]%}%1{✗%}"
ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg[blue]%})"
