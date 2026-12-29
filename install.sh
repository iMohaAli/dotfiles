#!/usr/bin/env bash
# Restore the rofi rice on a fresh Arch install.
# Run as user imohaali (not root): bash dotfiles/install.sh
# Safe to run more than once.
set -euo pipefail

say()  { printf '\n==> %s\n' "$1"; }
fail() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

REPO=$(cd "$(dirname "$0")" && pwd)

if [ "$(id -un)" != imohaali ]; then fail "run this as user imohaali"; fi
for d in system wallpapers; do
  if [ ! -d "$REPO/$d" ]; then fail "missing folder: $d"; fi
done

PKGS=(
  base-devel git
  hyprland waybar rofi kitty dunst swaybg sddm
  grim slurp jq wl-clipboard libnotify qt5-declarative qt6-declarative qt6-wayland
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk hyprpolkitagent
  pipewire pipewire-pulse pipewire-alsa wireplumber libpulse pavucontrol
  networkmanager bluez bluez-utils blueman sof-firmware
  nvidia-open nvidia-prime libva-nvidia-driver intel-ucode upower brightnessctl
  ttf-dejavu ttf-nerd-fonts-symbols-mono ttf-amiri
  firefox nemo python qt6-svg
)

say "Installing packages"
sudo pacman -Syu --needed "${PKGS[@]}"

if ! pacman -Q visual-studio-code-bin >/dev/null 2>&1; then
  say "Installing VS Code from the AUR"
  tmp=$(mktemp -d)
  git clone https://aur.archlinux.org/visual-studio-code-bin.git "$tmp/vscode"
  (cd "$tmp/vscode" && makepkg -si --needed)
  rm -rf "$tmp"
fi

say "Copying user configs"
stamp=$(date +%Y%m%d-%H%M%S)
mkdir -p "$HOME/.config"
for src in "$REPO"/*/.config/*; do
  dest="$HOME/.config/${src##*/}"
  if [ -e "$dest" ]; then
    mkdir -p "$HOME/config-backup-$stamp"
    cp -a "$dest" "$HOME/config-backup-$stamp/"
  fi
  cp -a "$src" "$HOME/.config/"
done

# Adjust the installed copy only; the file in the repo stays unchanged.
lua="$HOME/.config/hypr/hyprland.lua"
sed -i 's|^local files *=.*|local files    = "nemo"|' "$lua"
sed -i 's|/opt/vscode/code --no-sandbox|code|' "$lua"

say "Adding the app store to the launcher"
mkdir -p "$HOME/.local/share/applications"
printf '[Desktop Entry]\nType=Application\nName=Apps Store\nExec=%s/.config/store/store\n' "$HOME" > "$HOME/.local/share/applications/store.desktop"

say "Copying wallpapers"
mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots"
cp "$REPO"/wallpapers/*.png "$HOME/Pictures/Wallpapers/"

say "Installing the SDDM theme"
sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo cp -r "$REPO/system/usr/share/sddm/themes/rofi" /usr/share/sddm/themes/
sudo cp "$REPO/system/etc/sddm.conf.d/zz-rofi.conf" /etc/sddm.conf.d/

say "Allowing the power profile switch"
sudo mkdir -p /etc/tmpfiles.d
sudo cp "$REPO/system/etc/tmpfiles.d/platform-profile.conf" /etc/tmpfiles.d/
sudo systemd-tmpfiles --create /etc/tmpfiles.d/platform-profile.conf

if command -v grub-mkconfig >/dev/null && sudo test -d /boot/grub; then
  say "Installing the GRUB theme"
  sudo mkdir -p /boot/grub/themes
  sudo cp -r "$REPO/system/boot/grub/themes/rofi" /boot/grub/themes/
  line='GRUB_THEME="/boot/grub/themes/rofi/theme.txt"'
  if [ ! -e /etc/default/grub.bak ]; then sudo cp /etc/default/grub /etc/default/grub.bak; fi
  if grep -qE '^#?GRUB_THEME=' /etc/default/grub; then
    sudo sed -i -E "s|^#?GRUB_THEME=.*|$line|" /etc/default/grub
  else
    echo "$line" | sudo tee -a /etc/default/grub >/dev/null
  fi
  sudo grub-mkconfig -o /boot/grub/grub.cfg
else
  say "GRUB not found, skipping its theme"
fi

say "Loading the terminal prompt"
if ! grep -q 'rofi-blocks.bash' "$HOME/.bashrc" 2>/dev/null; then
  echo 'source ~/.config/kitty/rofi-blocks.bash' >> "$HOME/.bashrc"
fi

say "Enabling services"
sudo systemctl enable NetworkManager.service bluetooth.service sddm.service

say "Done. Reboot the laptop."
