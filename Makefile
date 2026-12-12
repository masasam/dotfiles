export PATH := ${HOME}/.local/bin:${HOME}/.local/share/mise/shims:/usr/local/bin:/usr/local/sbin:/usr/bin
export GOPATH := ${HOME}

ARCHLINUX_BACKUP_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))archlinux

BASE_PKGS	:= filesystem gcc-libs glibc bash coreutils file findutils gawk grep
BASE_PKGS	+= util-linux bzip2 gzip xz licenses pacman systemd systemd-sysvcompat
BASE_PKGS	+= iputils iproute2 autoconf automake binutils bison fakeroot flex gcc
BASE_PKGS	+= m4 patch pkgconf texinfo which archlinux-keyring debugedit libtool
BASE_PKGS	+= make groff sudo pciutils psmisc shadow procps-ng sed tar gettext

PACKAGES	:= base base-devel go zsh git vim tmux keychain unrar xsel atool fd
PACKAGES	+= unace iperf valgrind noto-fonts-emoji inkscape file-roller xclip
PACKAGES	+= ipcalc traceroute debootstrap oath-toolkit gvfs-smb zsh-completions
PACKAGES	+= imagemagick lynx the_silver_searcher cifs-utils elinks satty mold
PACKAGES	+= firefox firefox-i18n-ja gimp strace lhasa tig highlight pwgen btop
PACKAGES	+= rsync nodejs debian-archive-keyring aria2 nmap ffmpeg asciidoc sbcl
PACKAGES	+= aspell aspell-en screen mosh diskus gdb wmctrl linux-docs htop ncdu
PACKAGES	+= tcpdump gvfs lzop poppler-data cpio sysprof pkgfile p7zip ruby-rdoc
PACKAGES	+= optipng arch-install-scripts pandoc jq pkgstats ruby ethtool
PACKAGES	+= texlive-langjapanese tokei texlive-latexextra ctags hdparm eog curl
PACKAGES	+= typescript llvm llvm-libs lldb tree w3m whois csvkit shellcheck fzf
PACKAGES	+= zsh-syntax-highlighting yq ansible parallel alsa-utils geckodriver
PACKAGES	+= bash-completion mathjax expect obs-studio cscope pdfgrep cmatrix
PACKAGES	+= jpegoptim nethogs plocate pacman-contrib x11-ssh-askpass streamlink
PACKAGES	+= jhead sshfs fping syncthing terraform bat ttf-font-awesome kooha
PACKAGES	+= ripgrep stunnel mpv firejail noto-fonts-extra gnome-calculator bc
PACKAGES	+= smartmontools wireshark-cli lsof watchexec lazygit yazi pdfpc
PACKAGES	+= gtop convmv man-db baobab ioping ruby-irb mkcert findomain
PACKAGES	+= guetzli fabric detox usleep libvterm bind lame git-lfs hex miller
PACKAGES	+= diffoscope dust rbw eza sslscan pyright miniserve fdupes xsv opencv
PACKAGES	+= gron typescript-language-server dateutils time rust rust-analyzer
PACKAGES	+= dconf-editor gopls difftastic csvlens cloc eslint prettier trivy
PACKAGES	+= gnome-sound-recorder yaml-language-server papers typst discord
PACKAGES	+= mission-center pass gitui sqlitebrowser git-delta speedtest-cli
PACKAGES	+= jc fx httpie bash-language-server editorconfig-core-c hexedit tldr
PACKAGES	+= pv perl-net-ip lshw xdotool sshuttle packer libreoffice-fresh-ja
PACKAGES	+= ast-grep dosfstools unzip zig zls gitleaks reflector ghq biome
PACKAGES	+= spotify-launcher lximage-qt ruby-lsp python-lsp-server gnumeric
PACKAGES	+= tailwindcss-language-server python-openpyxl python-xlsxwriter
PACKAGES	+= python-pandas googleworkspace-cli

PACMAN		:= sudo pacman -S --needed
SYSTEMD_ENABLE	:= sudo systemctl --now enable
SAFE_LINK	:= python3 ${PWD}/.config/workstationctl/workstationctl.py link
SAFE_SYSTEM_LINK := sudo python3 ${PWD}/.config/workstationctl/workstationctl.py link --allow-outside-home --backup-directory /var/lib/dotfiles/backups
ZIG_CACHE	:= ${PWD}/.cache/zig

.DEFAULT_GOAL := help
.PHONY: all allinstall allupdate allbackup backup git-hooks doctor backups restore-plan mise-secrets
.PHONY: neomutt-oauth-authorize neomutt-oauth-test tts ocr thinkpad-audio relay check-relay
.PHONY: check check-hypr check-workspace-toggle check-dotctl check-deskctl check-zshctl check-tts check-ocr
.PHONY: check-format check-lint check-emacs check-zsh check-foot check-waybar check-workstationctl
.PHONY: check-secrets check-secrets-staged check-mise-security

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
	| sort \
	| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

all: allinstall allupdate allbackup

git-hooks: ## Enable the tracked Git hooks for this repository
	git config --local core.hooksPath .githooks

check: check-format check-lint check-hypr check-workspace-toggle check-dotctl check-deskctl check-zshctl check-emacs check-zsh check-foot check-waybar check-workstationctl check-tts check-ocr check-relay check-mise-security check-secrets ## Validate maintained dotfile code

check-format:
	cargo fmt --manifest-path ${PWD}/.config/dotctl/Cargo.toml -- --check
	cargo fmt --manifest-path ${PWD}/.config/hypr/workspace-toggle/Cargo.toml -- --check
	zig fmt --check ${PWD}/.config/hypr/deskctl/build.zig ${PWD}/.config/hypr/deskctl/src/main.zig ${PWD}/.config/zshctl/build.zig ${PWD}/.config/zshctl/src/main.zig
	ruff format --check ${PWD}/.config/workstationctl ${PWD}/.config/codex ${PWD}/.config/tts ${PWD}/.config/ocr ${PWD}/.config/mise/check_security.py ${PWD}/.mutt/oauth2.py ${PWD}/.githooks/pre-commit ${PWD}/.githooks/pre-push

check-lint:
	cargo clippy --locked --all-targets --manifest-path ${PWD}/.config/dotctl/Cargo.toml -- -D warnings
	cargo clippy --locked --all-targets --manifest-path ${PWD}/.config/hypr/workspace-toggle/Cargo.toml -- -D warnings
	ruff check ${PWD}/.config/workstationctl ${PWD}/.config/codex ${PWD}/.config/tts ${PWD}/.config/ocr ${PWD}/.config/mise/check_security.py ${PWD}/.mutt/oauth2.py ${PWD}/.githooks/pre-commit ${PWD}/.githooks/pre-push

check-relay:
	set -e
	ruff format --check ${PWD}/.config/relay
	ruff check ${PWD}/.config/relay
	python3 ${PWD}/.config/relay/test_relay.py

relay: ## Install clipboard-only CLI conversation relay
	set -e
	mkdir -p ${HOME}/.local/bin
	$(SAFE_LINK) ${PWD}/.config/relay/relay.py ${HOME}/.local/bin/relay

check-hypr:
	luac -p ${PWD}/.config/hypr/hyprland.lua ${PWD}/.config/hypr/modules/*.lua
	lua ${PWD}/.config/hypr/check-config.lua

check-workspace-toggle:
	cargo test --locked --manifest-path ${PWD}/.config/hypr/workspace-toggle/Cargo.toml

check-dotctl:
	cargo test --locked --manifest-path ${PWD}/.config/dotctl/Cargo.toml

check-deskctl:
	ZIG_GLOBAL_CACHE_DIR=${ZIG_CACHE} zig build --build-file ${PWD}/.config/hypr/deskctl/build.zig test -Doptimize=ReleaseSafe

check-zshctl:
	ZIG_GLOBAL_CACHE_DIR=${ZIG_CACHE} zig build --build-file ${PWD}/.config/zshctl/build.zig test -Doptimize=ReleaseSafe

check-emacs:
	set -e
	emacs --batch --quick -l ${PWD}/.emacs.d/check-config.el
	emacs --batch --quick -l ${PWD}/.emacs.d/test-chrome.el -f ert-run-tests-batch-and-exit

check-zsh:
	zsh -n ${PWD}/.zshrc

check-foot:
	foot --config=${PWD}/.config/foot/foot.ini --check-config

check-waybar:
	sed '1d' ${PWD}/.config/waybar/config.jsonc | jq -e . >/dev/null

check-workstationctl:
	python3 ${PWD}/.config/workstationctl/test_workstationctl.py

check-tts:
	python3 ${PWD}/.config/tts/test_ttsctl.py

check-ocr:
	python3 ${PWD}/.config/ocr/test_ocrctl.py

check-secrets: ## Scan Git history for secrets, allowing only the redacted legacy baseline
	gitleaks git --redact --no-banner --baseline-path=${PWD}/.gitleaks-baseline.json --log-opts="--all --no-textconv" ${PWD}

check-secrets-staged: check-mise-security ## Scan staged changes before commit
	bash -o pipefail -c 'git diff --cached --no-ext-diff --no-textconv --no-color --unified=0 | sed -n "/^+++ /d; s/^+//p" | gitleaks stdin --redact --no-banner'

check-mise-security: ## Verify public mise config and encrypted secret storage
	python3 ${PWD}/.config/mise/check_security.py

doctor: ## Diagnose commands, encryption, and deployed links without changing anything
	python3 ${PWD}/.config/workstationctl/workstationctl.py doctor --repository ${PWD}

backups: ## List safe-link backup snapshots
	python3 ${PWD}/.config/workstationctl/workstationctl.py backups

restore-plan: ## Show how the latest safe-link backup would be restored
	python3 ${PWD}/.config/workstationctl/workstationctl.py restore-plan

${HOME}/.local:
	mkdir -p $<

rclone: ## Init rclone
	$(PACMAN) $@
	chmod 600 ${PWD}/.config/rclone/rclone.conf
	$(SAFE_LINK) ${PWD}/.config/rclone ${HOME}/.config/rclone

gnupg: ## Deploy gnupg (Run after rclone)
	$(PACMAN) $@ git-crypt
	mkdir -p ${HOME}/.$@
	$(SAFE_LINK) ${PWD}/.$@/gpg-agent.conf ${HOME}/.$@/gpg-agent.conf

ssh: ## Init ssh
	$(PACMAN) open$@
	mkdir -p ${HOME}/.$@
	chmod 600 ${HOME}/.ssh/id_rsa
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/ssh/sshd_config /etc/ssh/sshd_config

emacs: ## Init emacs
	$(PACMAN) emacs-wayland
	$(SAFE_LINK) ${PWD}/.emacs.d ${HOME}/.emacs.d

init: ## Initial deploy dotfiles
	$(MAKE) git-hooks
	$(MAKE) dotctl
	$(MAKE) zshctl
	$(MAKE) workstationctl
	$(SAFE_LINK) ${PWD}/.config/btop ${HOME}/.config/btop
	$(SAFE_LINK) ${PWD}/.lesskey ${HOME}/.lesskey
	lesskey
	for item in zshrc vimrc myclirc tmux.conf screenrc aspell.conf gitconfig netrc authinfo; do
		$(SAFE_LINK) ${PWD}/.$$item ${HOME}/.$$item
	done
	chmod 600 ${PWD}/.netrc
	mkdir -p ${HOME}/.config/mpv
	$(SAFE_LINK) ${PWD}/.config/mpv/mpv.conf ${HOME}/.config/mpv/mpv.conf
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/hosts /etc/hosts
	$(SAFE_SYSTEM_LINK) ${PWD}/.vimrc /root/.vimrc

base: ## Install base and base-devel package
	$(PACMAN) $(BASE_PKGS)

install: ## Install arch linux packages using pacman
	$(PACMAN) $(PACKAGES)
	$(PACMAN) pkgfile
	sudo pkgfile --update

hyprland: ## Setup hyprland
	$(PACMAN) hyprland fuzzel wlr-randr waybar brightnessctl hyprlock
	$(PACMAN) xdg-desktop-portal-hyprland hypridle network-manager-applet
	$(PACMAN) mako hyprshot qt5ct qt6ct kvantum kvantum-qt5 hyprpolkitagent
	$(PACMAN) hyprsunset pavucontrol wl-clip-persist nwg-displays pipewire
	$(PACMAN) wireplumber pipewire-pulse pcmanfm-qt xdg-desktop-portal-gtk
	$(PACMAN) wl-clipboard hyprpaper wf-recorder
	$(SAFE_LINK) ${PWD}/.config/systemd/user/wireplumber.service.d/10-upower.conf ${HOME}/.config/systemd/user/wireplumber.service.d/10-upower.conf
	systemctl --user daemon-reload
	$(MAKE) deskctl
	$(MAKE) workspace-toggle
	yay -S --needed wlogout
	$(SAFE_LINK) ${PWD}/.config/hypr ${HOME}/.config/hypr
	$(SAFE_LINK) ${PWD}/.config/waybar ${HOME}/.config/waybar
	$(SAFE_LINK) ${PWD}/.config/mako ${HOME}/.config/mako
	$(SAFE_LINK) ${PWD}/.config/fuzzel ${HOME}/.config/fuzzel
	mkdir -p ${HOME}/.config/wlogout
	$(SAFE_SYSTEM_LINK) ${PWD}/.config/wlogout/wlogout.desktop /usr/share/applications/wlogout.desktop
	$(SAFE_LINK) ${PWD}/.config/wlogout/style.css ${HOME}/.config/wlogout/style.css
	yay -S --needed snappy-switcher
	$(SAFE_LINK) ${PWD}/.config/snappy-switcher/config.ini ${HOME}/.config/snappy-switcher/config.ini

hyprwhspr: ## Setup hyprwhspr for voice input
	yay -S --needed hyprwhspr
	$(SAFE_LINK) ${PWD}/.config/hyprwhspr/config.json ${HOME}/.config/hyprwhspr/config.json
	hyprwhspr setup
	systemctl --user disable --now hyprwhspr.service
	$(SAFE_LINK) ${PWD}/.config/hyprwhspr/ondemand.py ${HOME}/.config/hyprwhspr/ondemand.py
	$(SAFE_LINK) ${PWD}/.config/systemd/user/hyprwhspr-idle.service ${HOME}/.config/systemd/user/hyprwhspr-idle.service
	systemctl --user daemon-reload

thinkpad-audio: ## Recover ThinkPad X1 Carbon Gen 10 audio on login
	$(SAFE_LINK) ${PWD}/.config/audio ${HOME}/.config/audio
	$(SAFE_LINK) ${PWD}/.config/systemd/user/thinkpad-audio-recovery.service ${HOME}/.config/systemd/user/thinkpad-audio-recovery.service
	$(SAFE_LINK) ${PWD}/.config/systemd/user/thinkpad-audio-prepare.service ${HOME}/.config/systemd/user/thinkpad-audio-prepare.service
	systemctl --user daemon-reload
	systemctl --user enable --now thinkpad-audio-prepare.service thinkpad-audio-recovery.service

tts: ## Setup local Japanese text-to-speech
	uv tool install --force --python 3.13 'piper-tts[ja,http]==1.8.0'
	mkdir -p ${HOME}/.local/share/piper/voices ${HOME}/.config/systemd/user
	${HOME}/.local/share/uv/tools/piper-tts/bin/python -m piper.download_voices --data-dir ${HOME}/.local/share/piper/voices ja_JA-hi_fi_captain-medium
	${HOME}/.local/share/uv/tools/piper-tts/bin/python -m piper.download_voices --data-dir ${HOME}/.local/share/piper/voices en_US-lessac-medium
	$(SAFE_LINK) ${PWD}/.config/tts ${HOME}/.config/tts
	$(SAFE_LINK) ${PWD}/.config/systemd/user/piper-tts.service ${HOME}/.config/systemd/user/piper-tts.service
	$(SAFE_LINK) ${PWD}/.config/systemd/user/piper-tts-en.service ${HOME}/.config/systemd/user/piper-tts-en.service
	systemctl --user daemon-reload

ocr: ## Setup PP-OCRv6 medium screen-region OCR
	$(PACMAN) hyprshot wl-clipboard libnotify
	uv tool install --force --python 3.13 --with 'paddlex==3.7.2' 'paddleocr==3.7.0'
	uv pip install --python ${HOME}/.local/share/uv/tools/paddleocr/bin/python 'paddlepaddle==3.3.0' --index https://www.paddlepaddle.org.cn/packages/stable/cpu/
	mkdir -p ${HOME}/.local/bin
	$(SAFE_LINK) ${PWD}/.config/ocr ${HOME}/.config/ocr
	$(SAFE_LINK) ${PWD}/.config/ocr/ocrctl.py ${HOME}/.local/bin/ocrctl
	${HOME}/.config/ocr/ocrctl.py warmup

greetd: ## Setup greetd
	$(PACMAN) $@ greetd-tuigreet terminus-font
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/$@/config.toml /etc/$@/config.toml
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/pam.d/greetd /etc/pam.d/greetd
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/vconsole.conf /etc/vconsole.conf
	systemctl enable greetd.service

logicool: ## Setup logicool mouse
	$(PACMAN) solaar

goinstall: ${HOME}/.local ## Install go packages
	go install golang.org/x/tools/cmd/goimports@latest
	go install github.com/kyoshidajp/ghkw@latest
	go install github.com/simeji/jid/cmd/jid@latest
	go install github.com/jmhodges/jsonpp@latest
	go install github.com/mithrandie/csvq@latest

mise: ## Setup mise
	$(PACMAN) mise
	$(SAFE_LINK) ${PWD}/.config/mise/config.toml ${HOME}/.config/mise/config.toml
	mise install

mise-secrets: ## Deploy private mise environment after git-crypt unlock
	chmod 600 ${PWD}/.config/mise/secrets.toml
	$(SAFE_LINK) ${PWD}/.config/mise/secrets.toml ${HOME}/.config/mise/secrets.toml

mise-update: ## Interactively update and repin mise tools
	mise upgrade --bump --interactive

deskctl: ## Build Hyprland desktop controller
	ZIG_GLOBAL_CACHE_DIR=${ZIG_CACHE} zig build --build-file ${PWD}/.config/hypr/deskctl/build.zig -Doptimize=ReleaseSafe

zshctl: ${HOME}/.local ## Build and deploy zsh helper utilities
	ZIG_GLOBAL_CACHE_DIR=${ZIG_CACHE} zig build --build-file ${PWD}/.config/zshctl/build.zig -Doptimize=ReleaseSafe
	mkdir -p ${HOME}/.local/bin
	$(SAFE_LINK) ${PWD}/.config/zshctl/zig-out/bin/zshctl ${HOME}/.local/bin/zshctl

workstationctl: ${HOME}/.local ## Deploy Python workstation utilities
	chmod a+x ${PWD}/.config/workstationctl/workstationctl.py
	mkdir -p ${HOME}/.local/bin
	$(SAFE_LINK) ${PWD}/.config/workstationctl/workstationctl.py ${HOME}/.local/bin/workstationctl
	$(SAFE_LINK) ${PWD}/.config/workstationctl/prune_yay_cache.py ${HOME}/.local/bin/yay-cache-prune

workspace-toggle: ## Build Hyprland workspace window toggle
	cargo build --locked --release --manifest-path ${PWD}/.config/hypr/workspace-toggle/Cargo.toml

dotctl: ${HOME}/.local ## Build and deploy general dotfile utilities
	cargo build --locked --release --manifest-path ${PWD}/.config/dotctl/Cargo.toml
	mkdir -p ${HOME}/.local/bin
	$(SAFE_LINK) ${PWD}/.config/dotctl/target/release/dotctl ${HOME}/.local/bin/dotctl

codex: ## Setup openai codex
	mise install codex
	$(SAFE_LINK) ${PWD}/.config/codex/config.toml ${HOME}/.codex/config.toml
	mkdir -p ${HOME}/.codex/hooks
	chmod a+x ${PWD}/.config/codex/codex_notify.py
	$(SAFE_LINK) ${PWD}/.config/codex/codex_notify.py ${HOME}/.codex/hooks/codex_notify.py
	${HOME}/.codex/hooks/codex_notify.py

agy: ## Setup antigravity-cli
	mise install agy
	mkdir -p ~/.gemini/antigravity-cli
	$(SAFE_LINK) ${PWD}/.config/antigravity-cli/settings.json ${HOME}/.gemini/antigravity-cli/settings.json

codexdesktop: ## Setup openai codex app
	yay -S --needed openai-codex-desktop

herdr: ## Setup herdr
	mise use -g herdr
	$(SAFE_LINK) ${PWD}/.config/herdr/config.toml ${HOME}/.config/herdr/config.toml

neomutt: ## Init neomutt mail client
	$(PACMAN) neomutt urlscan libsecret
	mkdir -p ${HOME}/.mutt
	$(SAFE_LINK) ${PWD}/.muttrc ${HOME}/.muttrc
	mkdir -p ${HOME}/.config/urlscan
	$(SAFE_LINK) ${PWD}/.config/urlscan/config.json ${HOME}/.config/urlscan/config.json
	chmod a+x ${PWD}/.mutt/oauth2.py
	for item in mailcap certificates aliases signature account.rc oauth2.py; do $(SAFE_LINK) ${PWD}/.mutt/$$item ${HOME}/.mutt/$$item; done

neomutt-oauth-authorize: ## Authorize Gmail OAuth and save the token in Secret Service
	${HOME}/.mutt/oauth2.py --verbose --authorize --provider google --authflow localhostauthcode

neomutt-oauth-test: ## Test Gmail IMAP and SMTP with the saved OAuth token
	${HOME}/.mutt/oauth2.py --verbose --test

alacritty: ## Init alacritty terminal
	$(PACMAN) $@
	$(SAFE_LINK) ${PWD}/.config/$@ ${HOME}/.config/$@

foot: ## Init foot terminal
	$(PACMAN) $@
	mkdir -p ${HOME}/.config/foot
	$(SAFE_LINK) ${PWD}/.config/foot/foot.ini ${HOME}/.config/foot/foot.ini

ghostty: ## Init ghostty terminal
	$(PACMAN) $@
	mkdir -p ${HOME}/.config/$@
	$(SAFE_LINK) ${PWD}/.config/$@/config ${HOME}/.config/$@/config

kitty: # Init kitty terminal
	$(PACMAN) $@
	mkdir -p ${HOME}/.config/$@
	$(SAFE_LINK) ${PWD}/.config/$@/$@.conf ${HOME}/.config/$@/$@.conf
	$(SAFE_LINK) ${PWD}/.config/kitty/current-theme.conf ${HOME}/.config/kitty/current-theme.conf

rio: # Init rio terminal
	$(PACMAN) $@
	$(SAFE_LINK) ${PWD}/.config/$@ ${HOME}/.config/$@

tree-sitter: ## Install tree-sitter
	$(PACMAN) tree-sitter tree-sitter-rust tree-sitter-bash tree-sitter-python
	$(PACMAN) tree-sitter-javascript tree-sitter-c
	yay -S --needed tree-sitter-typescript
	yay -S --needed tree-sitter-json
	yay -S --needed tree-sitter-css
	yay -S --needed tree-sitter-yaml
	yay -S --needed tree-sitter-html

dnsmasq: ## Init dnsmasq
	$(PACMAN) $@
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/$@/resolv.$@.conf /etc/resolv.$@.conf
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/$@/$@.conf /etc/$@.conf
	sudo mkdir -p /etc/NetworkManager
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/NetworkManager/NetworkManager.conf /etc/NetworkManager/NetworkManager.conf

tlp: ## Setting for power saving and preventing battery deterioration
	$(PACMAN) $@ tlp-pd powertop
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/$@.conf /etc/$@.conf
	$(SYSTEMD_ENABLE) $@.service
	$(SYSTEMD_ENABLE) tlp-pd.service

lvfs: ## For Linux Vendor Firmware Service
	$(PACMAN) fwupd dmidecode
	sudo dmidecode -s bios-version

uefiupdate: ## Update system firmware and uefi
	for action in refresh get-updates update; do fwupdmgr $$action; done

gtk-theme: ## Set gtk theme
	$(PACMAN) gnome-themes-extra
	gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark
	$(SAFE_LINK) ${PWD}/.config/gtk-4.0 ${HOME}/.config/gtk-4.0
	$(SAFE_LINK) ${PWD}/.config/gtk-3.0 ${HOME}/.config/gtk-3.0

throttled: ## Workaround for Intel throttling issues in thinkpad x1 carbon gen6
	$(PACMAN) throttled
	$(SYSTEMD_ENABLE) throttled

keyring: ${HOME}/.local ## Init gnome keyrings
	$(PACMAN) seahorse
	$(SAFE_LINK) ${HOME}/backup/keyrings ${HOME}/.local/share/keyrings

fcitx-mozc: ## Install fcitx-mozc
	$(PACMAN) fcitx5-im fcitx5-mozc
	yay -S --needed fcitx5-skin-adwaita-dark
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/environment /etc/environment
	$(SAFE_LINK) ${PWD}/.config/fcitx5/conf/clipboard.conf ${HOME}/.config/fcitx5/conf/clipboard.conf
	$(SAFE_LINK) ${HOME}/backup/mozc ${HOME}/.mozc
	$(SAFE_LINK) ${PWD}/.config/fcitx5/conf/classicui.conf ${HOME}/.config/fcitx5/conf/classicui.conf

ttf-cica: ## Install Cica font
	yay -S --needed $@

dconfsetting: # Initial dconf setting
	$(PACMAN) dconf-editor
	dconf write /org/gnome/desktop/input-sources/xkb-options "['ctrl:nocaps']"
	dconf write /org/gnome/desktop/interface/gtk-theme "'Adwaita-dark'"
	dconf write /org/gnome/desktop/interface/gtk-key-theme "'Emacs'"
	dconf write /org/gnome/desktop/interface/text-scaling-factor 1
	dconf write /org/gnome/desktop/interface/cursor-size 30
	dconf write /org/gnome/desktop/interface/clock-show-date true
	dconf write /org/gnome/desktop/interface/clock-show-weekday true
	dconf write /org/gnome/desktop/interface/show-battery-percentage true
	dconf write /org/gnome/desktop/wm/keybindings/activate-window-menu "['']"
	dconf write /org/gnome/desktop/search-providers/disable-external true
	dconf write /org/gnome/desktop/privacy/remember-recent-files false
	dconf write /org/gnome/shell/keybindings/toggle-overview "['<Alt>space']"
	dconf write /org/gnome/mutter/dynamic-workspaces false

printer: ## Setup printer
	$(PACMAN) cups cups-pdf avahi nss-mdns
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/nsswitch.conf /etc/nsswitch.conf
	$(SYSTEMD_ENABLE) cups.service
	$(SYSTEMD_ENABLE) avahi-daemon.service

docker: ## Docker initial setup
	$(PACMAN) $@ $@-compose
	sudo usermod -aG $@ ${USER}
	$(SYSTEMD_ENABLE) $@.service

podman: ## Podman initial setup
	$(PACMAN) $@
	$(SYSTEMD_ENABLE) io.$@.service

mysql: ## mysql initial setup
	yay -S --needed mysql-clients80
	yay -S --needed mysql80
	sudo mysqld --initialize --user=mysql --basedir=/usr --datadir=/var/lib/mysql
	$(SYSTEMD_ENABLE) mysqld.service
	mysql_secure_installation

tailscale: ## tailscale initial setup
	$(PACMAN) $@
	$(SYSTEMD_ENABLE) $@d
	sudo $@ up

.ONESHELL:
postgresql: ## PostgreSQL initial setup
	$(PACMAN) $@
	cd /home
	sudo -u postgres initdb -E UTF8 --no-locale -D '/var/lib/postgres/data'
	$(SYSTEMD_ENABLE) postgresql.service
	sudo -u postgres createuser --interactive

eralchemy: ## Install eralchemy
	$(PACMAN) graphviz
	yay -S --needed $@

mycli: ## Init mycli
	mkdir -p ${HOME}/backup/$@
	yay -S --needed $@
	$(SAFE_LINK) ${HOME}/backup/$@/.$@-history ${HOME}/.$@-history

pgcli: ## Init pgcli
	mkdir -p ${HOME}/backup
	yay -S --needed $@
	$(SAFE_LINK) ${HOME}/backup/$@ ${HOME}/.config/$@

gcloud: ## Install google cloud SDK and setting
	$(PACMAN) $@ kubectl kubectx kustomize helm stern
	$(SAFE_LINK) ${HOME}/backup/gcloud ${HOME}/.config/gcloud

minikube: ## Setup minikube with kvm2
	$(PACMAN) $@ libvirt qemu-headless ebtables docker-machine
	yay -S --needed docker-machine-driver-kvm2
	sudo usermod -a -G libvirt ${USER}
	$(SYSTEMD_ENABLE) libvirtd.service
	$(SYSTEMD_ENABLE) virtlogd.service
	$@ config set vm-driver kvm2

kind: ## Setup kind (Kubernetes In Docker)
	mise install kind
	sudo sh -c "kind completion zsh > /usr/share/zsh/site-functions/_kind"

valkey: ## Valkey inital setup
	$(PACMAN) $@
	$(SYSTEMD_ENABLE) $@.service

dingo: ## Install dingo Google DNS over HTTPS
	$(PACMAN) $@
	$(SYSTEMD_ENABLE) $@.service

ccls: ## Install c,c++ language server
	$(PACMAN) $@

emacspeak: ## Install emacspeak for blind person
	yay -S --needed $@

aur: ## Install arch linux AUR packages using yay
	yay -S --needed downgrade git-secrets grok-build pscale-cli turso-bin vscode-langservers-extracted zoom

aurplus: ## Install arch linux AUR packages using yay
	yay -S --needed appimagelauncher asunder hermes-agent nkf rgxg rtags terraformer-bin

wkhtmltopdf: ## Install wkhtmltopdf
	yay -S --needed wkhtmltopdf-bin

sequeler: ## Install gui database tools
	yay -S --needed $@

beekeeper: ## Setup beekeeper-studio
	$(PACMAN) html-xml-utils
	yay -S --needed $@-studio-bin
	$(SAFE_LINK) ${HOME}/backup/$@-studio ${HOME}/.config/$@-studio

gh: ## Install and setup github-cli
	$(PACMAN) github-cli
	$(SAFE_LINK) ${HOME}/backup/gh ${HOME}/.config/gh
	gh completion -s zsh > ${HOME}/.zfunc/_gh

bluetooth: # Setup bluetooth
	$(PACMAN) bluez bluez-utils blueman bluetui
	$(SYSTEMD_ENABLE) bluetooth.service
	$(SAFE_SYSTEM_LINK) ${PWD}/etc/bluetooth/main.conf /etc/bluetooth/main.conf

aws: ${HOME}/.local ## Init aws cli
	mise use -g aws-cli
	$(SAFE_LINK) ${PWD}/.$@ ${HOME}/.$@

tmuxp: ${HOME}/.local ## Install tmuxp
	$(PACMAN) $@
	$(SAFE_LINK) ${PWD}/.config/main.yaml ${HOME}/.config/main.yaml

psd: ## Profile-Sync-Daemon initial setup
	yay -S --needed profile-sync-daemon
	mkdir -p ${HOME}/.config/psd
	$(SAFE_LINK) ${PWD}/.config/psd/psd.conf ${HOME}/.config/psd/psd.conf
	echo "${USER} ALL=(ALL) NOPASSWD: /usr/bin/psd-overlay-helper" | sudo EDITOR='tee -a' visudo
	systemctl --user --now enable psd.service

chromium: ## Install chromium and noto-fonts and browserpass
	$(PACMAN) $@ browserpass-$@ noto-fonts noto-fonts-cjk
	make -C /usr/lib/browserpass hosts-$@-user
	$(SAFE_LINK) ${HOME}/backup/browserpass ${HOME}/.password-store

chrome: ## Install chrome and noto-fonts and browserpass
	yay -S --needed google-$@
	$(PACMAN) browserpass noto-fonts noto-fonts-cjk
	make -C /usr/lib/browserpass hosts-$@-user
	$(SAFE_LINK) ${HOME}/backup/browserpass ${HOME}/.password-store

browserpass-firefox:  ## Setup browserpass with firefox
	$(PACMAN) browserpass-firefox
	make -C /usr/lib/browserpass hosts-firefox-user
	$(SAFE_LINK) ${HOME}/backup/browserpass ${HOME}/.password-store

ollama: ## Init ollama
	$(PACMAN) $@
	$(SYSTEMD_ENABLE) $@.service
	ollama pull gemma4:12b

edge: ## Install edge
	yay -S --needed microsoft-edge-stable-bin

neovim: ## Init neovim
	$(PACMAN) $@
	$(SAFE_LINK) ${PWD}/.config/nvim ${HOME}/.config/nvim

mongodb: ## Mongodb initial setup
	$(PACMAN) $@ $@-tools
	$(SYSTEMD_ENABLE) $@.service

solargraph: ## Ruby language server and jekyll
	yay -S --needed ruby-$@ jekyll

gnuglobal: ${HOME}/.local ## Install gnu global
	$(PACMAN) global python-pygments

emacs-devel: ## Install development version of emacs
	git clone -b emacs-30 git@github.com:emacs-mirror/emacs.git ${HOME}/src/github.com/masasam/emacs
	cd ${HOME}/src/github.com/masasam/emacs && ./autogen.sh && ./configure && make && sudo make install && make clean
	rm -rf ${HOME}/.emacs.d/elpa

dvd: # Backup dvd media
	$(PACMAN) libdvdcss dvdbackup

backup: ## Backup arch linux packages
	set -e
	mkdir -p "$(ARCHLINUX_BACKUP_DIR)"
	pacman -Qnq > "$(ARCHLINUX_BACKUP_DIR)/pacmanlist"
	pacman -Qqem > "$(ARCHLINUX_BACKUP_DIR)/aurlist"

update: ## Update arch linux packages and save packages cache 3 generations
	python3 ${PWD}/.config/workstationctl/workstationctl.py archupdate

docker_image: docker
	docker build -t dotfiles ${PWD}

testbackup: docker_image ## Test this Makefile with mount backup directory
	docker run -it --name make$@ -v /home/${USER}/backup:${HOME}/backup:cached --name makefiletest -d dotfiles:latest /bin/bash
	for target in install init neomutt aur pipinstall goinstall; do
		docker exec -it make$@ sh -c "cd ${PWD}; make $${target}"
	done

test: docker_image ## Test this Makefile with docker without backup directory
	docker run -it --name make$@ -d dotfiles:latest /bin/bash
	for target in install init neomutt aur pipinstall goinstall; do
		docker exec -it make$@ sh -c "cd ${PWD}; make $${target}"
	done

testpath: ## Echo PATH
	PATH=$$PATH
	@echo $$PATH
	GOPATH=$$GOPATH
	@echo $$GOPATH

allinstall: dconfsetting rclone gnupg ssh install emacs init keyring mise foot ghostty rio alacritty tlp ttf-cica hyprland greetd dnsmasq fcitx-mozc neomutt lvfs aur beekeeper kind gtk-theme chrome ccls gh tree-sitter tailscale codex codexapp hyprwhspr tts ocr logicool

allupdate: update goinstall

allbackup: backup
