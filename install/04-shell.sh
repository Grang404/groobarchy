#!/usr/bin/env bash

source "$GROOB_DIR/install/core.sh"

clone_if_missing() {
	local url=$1
	local dest=$2
	local name
	name=$(basename "$dest")

	if [[ -d "$dest" ]]; then
		print_msg "$name already exists, skipping"
		return
	fi

	if git clone --depth=1 "$url" "$dest"; then
		print_success "$name installed"
	else
		print_warning "Failed to clone: $url"
	fi
}

clone_if_missing https://github.com/romkatv/gitstatus.git "$USER_HOME/.config/groobarchy/gitstatus"

if chsh -s /usr/bin/zsh "$SUDO_USER"; then
	print_success "zsh configured"
else
	print_warning "Changing shell to zsh for $SUDO_USER failed! Do it manually"
fi
