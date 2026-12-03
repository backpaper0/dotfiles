# PATH の順序を維持しながら重複を自動的に除去する
typeset -U path PATH

path=(
    "$HOME/.local/bin"
    $path
)

# Claude Code には Bash を使わせる
export CLAUDE_CODE_SHELL=/bin/bash