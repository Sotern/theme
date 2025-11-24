#!/usr/bin/env bash

set -e

# -------------------------------
# ФУНКЦИИ
# -------------------------------

check_dep() {
    if ! command -v "$1" &>/dev/null; then
        echo "[+] Устанавливаю $1 ..."
        sudo pacman -Sy --noconfirm "$1"
    else
        echo "[✔] $1 уже установлен"
    fi
}

# -------------------------------
# ПРОВЕРКА И УСТАНОВКА БАЗОВЫХ ЗАВИСИМОСТЕЙ
# -------------------------------

echo "=== Проверяю базовые зависимости ==="
check_dep git
check_dep curl
check_dep python3
check_dep grub
check_dep os-prober

if ! pacman -Qs base-devel >/dev/null; then
    echo "[+] Ставлю base-devel (для AUR)"
    sudo pacman -Sy --noconfirm base-devel
else
    echo "[✔] base-devel уже установлен"
fi

# -------------------------------
# YAY (AUR)
# -------------------------------
if ! command -v yay &>/dev/null; then
    echo "[+] yay не найден — устанавливаю..."
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd ..
else
    echo "[✔] yay уже установлен"
fi

# -------------------------------
# 0) HYPRLAND (AUR)
# -------------------------------

echo "=== Установка Hyprland из AUR ==="
yay -S --needed --noconfirm hyprland-git hyprpaper-git hypridle-git waybar-hyprland-git wlogout-git swaylock-effects-git

# -------------------------------
# 1) EXO THEME (WAYLAND) + hyprlock + gpu-screen-recorder
# -------------------------------

echo "=== Установка EXO Wayland Theme + доп. пакеты ==="

echo "[+] Устанавливаю зависимости EXO..."
sudo pacman -Sy --noconfirm \
    jq \
    imagemagick \
    python-pip \
    python-pillow \
    python-yaml \
    swww

echo "[+] Ставлю hyprlock и gpu-screen-recorder (AUR)..."
yay -S --needed --noconfirm hyprlock-git gpu-screen-recorder

echo "[+] Запускаю EXO без клонирования"
curl -sSL https://raw.githubusercontent.com/debuggyo/Exo/main/exoinstall.py -o exoinstall.py && python3 exoinstall.py

# -------------------------------
# 2) SilentSDDM
# -------------------------------

echo "=== Установка SilentSDDM ==="
git clone https://github.com/uiriansan/SilentSDDM.git
cd SilentSDDM
chmod +x install.sh
./install.sh
cd ..

# -------------------------------
# 3) Matrix-circle-grub-theme
# -------------------------------

echo "=== Установка Matrix Circle GRUB Theme ==="
git clone https://github.com/yeyushengfan258/Matrix-circle-grub-theme.git
cd Matrix-circle-grub-theme
chmod +x install.sh
./install.sh
cd ..

# -------------------------------
# ВКЛЮЧЕНИЕ WINDOWS В GRUB
# -------------------------------

echo "=== Настраиваю GRUB для обнаружения Windows ==="

sudo sed -i 's/^#*\s*\(GRUB_DISABLE_OS_PROBER=\).*/\1=false/' /etc/default/grub

if ! grep -q "GRUB_DISABLE_OS_PROBER=false" /etc/default/grub; then
    echo "GRUB_DISABLE_OS_PROBER=false" | sudo tee -a /etc/default/grub
fi

echo "[+] Обновляю grub.cfg"
if [ -d /boot/grub ]; then
    sudo grub-mkconfig -o /boot/grub/grub.cfg
else
    sudo grub-mkconfig -o /boot/efi/EFI/grub/grub.cfg
fi

echo "=== ГОТОВО ==="
echo "Hyprland, EXO, SDDM, GRUB и доп. пакеты успешно установлены."
