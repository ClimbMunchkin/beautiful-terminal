#!/usr/bin/env bash
#
# Скрипт удаления: откатывает изменения, сделанные install-zsh-omz-p10k.sh
#

set -euo pipefail

TARGET_USER="${SUDO_USER:-${USER}}"
FONTS_DIR="${HOME}/.local/share/fonts"
ZSHRC="${HOME}/.zshrc"
OH_MY_ZSH_DIR="${HOME}/.oh-my-zsh"
P10K_CONFIG="${HOME}/.p10k.zsh"

# ---- Определение пакетного менеджера ----
if command -v apt-get >/dev/null 2>&1; then
    PKG_MANAGER="apt"
elif command -v dnf >/dev/null 2>&1; then
    PKG_MANAGER="dnf"
elif command -v pacman >/dev/null 2>&1; then
    PKG_MANAGER="pacman"
else
    PKG_MANAGER="unknown"
fi

# ---- Функция удаления пакета ----
remove_package() {
    local pkg="$1"
    if [ "${PKG_MANAGER}" = "apt" ]; then
        sudo apt-get remove -y "$pkg" >/dev/null 2>&1 || true
    elif [ "${PKG_MANAGER}" = "dnf" ]; then
        sudo dnf remove -y "$pkg" >/dev/null 2>&1 || true
    elif [ "${PKG_MANAGER}" = "pacman" ]; then
        sudo pacman -Rns --noconfirm "$pkg" >/dev/null 2>&1 || true
    fi
}

# ---- Цветной вывод ----
info()  { printf '\033[1;34m[INFO]\033[0m  %s\n' "$*"; }
ok()    { printf '\033[1;32m[ OK ]\033[0m  %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m  %s\n' "$*"; }
err()   { printf '\033[1;31m[ERR ]\033[0m  %s\n' "$*" >&2; }

# ---- Проверка на root ----
if [ "$(id -u)" -eq 0 ] && [ -z "${SUDO_USER:-}" ]; then
    err "Не запускайте скрипт от root напрямую."
    err "Запустите как обычный пользователь: bash uninstall-zsh-omz-p10k.sh"
    exit 1
fi

echo -e "\033[1;31m⚠️  ВНИМАНИЕ!\033[0m"
echo "Этот скрипт удалит zsh, Oh My Zsh, powerlevel10k, плагины и шрифт FiraCode."
echo "Ваша оболочка будет изменена обратно на /bin/bash."
echo "Ваш файл ~/.zshrc будет сохранен как ~/.zshrc.uninstalled.bak"
echo ""

# По умолчанию читаем из stdin, но если /dev/tty реально доступен — переключаемся на него
INPUT_SOURCE="/dev/stdin"
(true < /dev/tty) 2>/dev/null && INPUT_SOURCE="/dev/tty"

read -r -p "Вы уверены, что хотите продолжить? [y/N]: " confirm < "$INPUT_SOURCE" || confirm="n"
case "${confirm}" in
    [yYдД]) ;;
    *) echo "Отменено."; exit 0 ;;
esac
echo ""

# ================= ОТКАТ ОБОЛОЧКИ =================

# 1. Меняем оболочку обратно на bash
CURRENT_SHELL="$(getent passwd "${TARGET_USER}" | cut -d: -f7)"
if [ "${CURRENT_SHELL}" = "/bin/zsh" ] || [ "${CURRENT_SHELL}" = "/usr/bin/zsh" ]; then
    info "Возвращаем оболочку /bin/bash для пользователя '${TARGET_USER}'..."
    # Если bash нет в /etc/shells, добавляем
    if ! grep -qx '/bin/bash' /etc/shells 2>/dev/null; then
        echo '/bin/bash' | sudo tee -a /etc/shells >/dev/null
    fi
    sudo chsh -s /bin/bash "${TARGET_USER}"
    ok "Оболочка по умолчанию изменена на /bin/bash (вступит в силу после перезапуска терминала)."
else
    ok "Оболочка по умолчанию уже не zsh (${CURRENT_SHELL}). Пропускаем."
fi


# ================= УДАЛЕНИЕ КОНФИГОВ И ПЛАГИНОВ =================

# 2. Бэкап и удаление .zshrc
if [ -f "${ZSHRC}" ]; then
    mv "${ZSHRC}" "${ZSHRC}.uninstalled.bak"
    ok "Файл ~/.zshrc сохранен как ~/.zshrc.uninstalled.bak"
else
    ok "Файл ~/.zshrc не найден."
fi

# 3. Удаление Oh My Zsh (вместе с плагинами и темой p10k)
if [ -d "${OH_MY_ZSH_DIR}" ]; then
    rm -rf "${OH_MY_ZSH_DIR}"
    ok "Директория ~/.oh-my-zsh удалена."
else
    ok "Директория ~/.oh-my-zsh не найдена."
fi

# 4. Удаление конфига p10k
if [ -f "${P10K_CONFIG}" ]; then
    rm -f "${P10K_CONFIG}"
    ok "Файл ~/.p10k.zsh удален."
else
    ok "Файл ~/.p10k.zsh не найден."
fi


# ================= УДАЛЕНИЕ ШРИФТОВ =================

# 5. Удаление FiraCode Nerd Font
if [ -d "${FONTS_DIR}" ]; then
    info "Удаление шрифтов FiraCode из ${FONTS_DIR}..."
    # Используем find, чтобы безопасно удалить все вариации шрифта
    find "${FONTS_DIR}" -maxdepth 1 -type f -name 'FiraCode*' -delete 2>/dev/null || true
    fc-cache -f >/dev/null 2>&1 || true
    ok "Шрифты FiraCode удалены."
fi

# 6. Откат шрифта терминала в GNOME
if command -v gsettings >/dev/null 2>&1; then
    if gsettings get org.gnome.desktop.interface monospace-font-name >/dev/null 2>&1; then
        if gsettings reset org.gnome.desktop.interface monospace-font-name 2>/dev/null; then
            ok "Шрифт терминала (GNOME) сброшен на системный по умолчанию."
        else
            warn "Не удалось сбросить шрифт GNOME."
        fi
    fi
fi


# ================= УДАЛЕНИЕ ПАКЕТА ZSH =================

# 7. Удаление пакета zsh
if command -v zsh >/dev/null 2>&1; then
    if [ "${PKG_MANAGER}" != "unknown" ]; then
        info "Удаление пакета zsh через ${PKG_MANAGER}..."
        remove_package "zsh"
        ok "Пакет zsh удален."
    else
        warn "Пакетный менеджер не распознан. Удалите zsh вручную."
    fi
fi

# ================= ИТОГ =================
echo
ok "Удаление завершено!"
cat <<EOF

    Все изменения успешно отменены.
    - Оболочка по умолчанию: /bin/bash
    - Ваш старый .zshrc сохранен как ~/.zshrc.uninstalled.bak
    
    ⚠️  ВАЖНО: Текущее окно терминала всё ещё работает в zsh.
    Пожалуйста, закройте его и откройте новое, чтобы вернуться в bash.

EOF