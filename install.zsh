#!/bin/zsh

if ! ls | grep -q "^install\.zsh$"; then
    echo "Error: install.zsh not found in current directory" >&2
    echo "Please cd to the directory containing install.zsh and run it again" >&2
    exit 1
fi

echo "*** Installing homebrew ***"
if ! command -v brew >/dev/null && [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || exit 1
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
echo "*** *** ***"

echo "*** Installing brew packages ***"
echo "- kitty"
brew install --cask kitty

echo "- neovim"
brew install neovim

echo "- yazi"
brew install yazi

echo "- zellij"
brew install zellij
brew install --cask font-caskaydia-mono-nerd-font
# Zellij.app (native window) has no brew cask: download it from https://zellij.dev into ~/Applications

echo "- asdf"
brew install asdf

echo "- pkgconfig"
brew install pkgconfig

echo "- libyaml"
brew install libyaml

echo "- imagemagick"
brew install imagemagick

echo "- postgresql"
brew install postgresql

echo "- ripgrep"
brew install ripgrep

echo "- fd"
brew install fd

echo "- headroom (used by the hcc alias)"
brew install pipx
pipx install headroom-ai
pipx ensurepath

echo "*** *** ***"

echo "*** Creating config symlinks ***"

# A real folder already at the target (made by a first run of the app)
# would get the link put inside it and keep shadowing the dotfiles: move it aside.
link() {
  local target=~/.config/$1
  mkdir -p ~/.config
  if [[ -e $target && ! -L $target ]]; then
    mv "$target" "$target.bak.$(date +%s)"
    echo "  moved existing $target aside"
  fi
  ln -sfh "$(pwd)/$1" "$target"
}

echo "- kitty"
link kitty

echo "- nvim"
link nvim

echo "- zellij"
link zellij

echo "*** *** ***"

echo "*** Installing oh-my-zsh ***"

if [[ -n "$ZSH" ]]; then
  echo "  oh-my-zsh already installed"
  ZSH="${ZSH:-$HOME/.oh-my-zsh}"
  ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"
else
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

echo "*** *** ***"

echo "*** Adding stuff to zshrc ***"
ZSHRC_PATH="$HOME/.zshrc"
SOURCE_COMMAND="source $(pwd)/.zshrc_dotfiles"

if grep -q "$SOURCE_COMMAND" "$ZSHRC_PATH"; then
    echo "  Line '$SOURCE_COMMAND' already exists in $ZSHRC_PATH"
else
     echo $SOURCE_COMMAND >> $ZSHRC_PATH
     echo "  Added '$SOURCE_COMMAND' to $ZSHRC_PATH"
     echo "  !!! Note that parts of your .zshrc might be overriden by .zshrc_dotfiles !!!"
fi

source "$ZSHRC_PATH"

if [[ -z "$ZSH_CUSTOM" ]]; then
  echo "!!! zsh custom not set !!!"
else
  git clone https://github.com/jeffreytse/zsh-vi-mode $ZSH_CUSTOM/plugins/zsh-vi-mode

  git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions
fi

PLUGINS_LINE_NUMBER=$(grep -n '^\s*plugins=' $ZSHRC_PATH | tail -1 | cut -d: -f1)
PLUGINS="git zsh-vi-mode zsh-autosuggestions asdf"

sed -i '' "${PLUGINS_LINE_NUMBER}c\\
plugins=($PLUGINS)\\
" "$ZSHRC_PATH"

echo "*** *** ***"

echo "To apply changes immediately, run: source ~/.zshrc"
