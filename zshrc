# コマンド履歴を保存するファイルのパス
HISTFILE="$HOME/.zsh_history"
# メモリ上に保持するコマンド履歴の最大件数
HISTSIZE=100000
# 履歴ファイルに保存するコマンド履歴の最大件数
SAVEHIST=100000

# 複数のターミナル（zsh セッション）間で履歴を共有する
setopt SHARE_HISTORY
# 同じコマンドを実行した場合、古い重複履歴を削除する
setopt HIST_IGNORE_ALL_DUPS
# 履歴ファイルに書き込む際、古い重複履歴を除外する
setopt HIST_SAVE_NO_DUPS
# 履歴検索時に同じコマンドを重複して表示しない
setopt HIST_FIND_NO_DUPS
# スペースから始まるコマンドを履歴に残さない
# パスワードなどを含むコマンドを履歴に残したくない場合に便利
setopt HIST_IGNORE_SPACE
# コマンド履歴に保存する際、余分な空白を取り除く
setopt HIST_REDUCE_BLANKS

# ========================================
# fzf の共通設定
# ========================================

# 検索欄を上部に配置し、枠線を表示する
export FZF_DEFAULT_OPTS="
  --layout=reverse
  --border
"

# ========================================
# fzf のコマンド履歴検索
# ========================================

# 履歴検索専用のプロンプトを表示する
export FZF_CTRL_R_OPTS="
  --prompt='History> '
"

# fzf の zsh 連携を有効にする
source <(fzf --zsh)


eval "$(starship init zsh)"
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
