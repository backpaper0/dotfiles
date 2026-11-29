# Git などのバージョン管理情報を取得する関数を読み込む
autoload -Uz vcs_info
# zsh のフック関数を登録するための関数を読み込む
autoload -Uz add-zsh-hook
# Git ブランチ名の表示形式を設定する
# %b: ブランチ名
# 例: main → (main)
zstyle ':vcs_info:git:*' formats '(%b)'
# プロンプト表示直前に vcs_info を実行する
add-zsh-hook precmd vcs_info
# PS1 内で変数展開を有効にする
setopt PROMPT_SUBST

PS1=$'%F{cyan}%~%f %F{magenta}${vcs_info_msg_0_}%f\n%F{blue}❯%f '
