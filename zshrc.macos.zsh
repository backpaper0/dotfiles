export EDITOR=code
export VISUAL=code

path=(
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    $path
)

# keg-only なので明示的にパスを通す。
# https://mise.jdx.dev/bootstrap/packages/brew.html#locate-an-installed-formula
for formula in curl fzf ripgrep starship; do
    if root="$(mise bootstrap packages where "brew:$formula" 2>/dev/null)"; then
        path=("$root/bin" $path)
    fi
done
unset formula root

source "${${(%):-%N}:A:h}/zshrc"
source "$(mise bootstrap packages where brew:zsh-syntax-highlighting)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
