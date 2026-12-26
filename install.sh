#!/bin/bash

set -e

# Rust (rustup)
    if ! command -v rustup >/dev/null 2>&1 && [ ! -x "$HOME/.cargo/bin/rustup" ]; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
    fi

OS="$(uname -s)"

if [ "$OS" = "Darwin" ]; then
  # Mac
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew installing....."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Make brew available in this script process right after installation.
    if [ -x /opt/homebrew/bin/brew ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi

  # chezmoi だけ先に入れる。残りは chezmoi apply 時に Brewfile から brew bundle で入る
  # (.chezmoiscripts/run_onchange_before_darwin-brew-bundle.sh.tmpl)
  if ! command -v chezmoi >/dev/null 2>&1; then
    brew install chezmoi
  fi
elif [ "$OS" = "Linux" ]; then
  # Linux / WSL
  sudo apt update
  sudo apt install -y fzf eza bat ripgrep tmux
  curl -sS https://starship.rs/install.sh | sh -s -- --yes

  if ! command -v chezmoi >/dev/null 2>&1; then
    mkdir -p "$HOME/bin"
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/bin"
    export PATH="$HOME/bin:$PATH"
  fi

  # vivid (LS_COLORS テーマ生成ツール): apt に無ければ cargo で入れる
  if ! command -v vivid >/dev/null 2>&1; then
    if sudo apt install -y vivid 2>/dev/null; then
      :
    elif command -v cargo >/dev/null 2>&1; then
      cargo install vivid
    else
      echo "vivid not installed (apt/cargo unavailable). Skipping."
    fi
  fi
fi



# dotfilesを適用
chezmoi init --apply https://github.com/TaroHubee/dotfiles.git

# vim-plug プラグインインストール
if command -v vim >/dev/null 2>&1; then
  if [ ! -f "$HOME/.vim/autoload/plug.vim" ]; then
    curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
      https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  fi

  vim +PlugInstall +qall
fi

echo "Complete Set Up !!!"
