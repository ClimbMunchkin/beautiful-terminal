#!/usr/bin/env bash
#
# Установка шрифта FiraCode Nerd Font + zsh + Oh My Zsh + powerlevel10k
#

set -euo pipefail

# ---- Параметры скачивания шрифтов ----
FONT_VERSION="v3.5.1"
FONT_NAME="FiraCode"
FONT_ZIP="${FONT_NAME}.zip"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/${FONT_VERSION}/${FONT_ZIP}"
FONTS_DIR="${HOME}/.local/share/fonts"
TMP_DIR="$(mktemp -d)"


# ---- Параметры установки p10k и oh-my-zsh----
ZSH_THEME_NAME="powerlevel10k/powerlevel10k"
P10K_REPO="https://github.com/romkatv/powerlevel10k.git"
OMZ_INSTALL_URL="https://raw.github.com/robbyrussell/oh-my-zsh/master/tools/install.sh"
TARGET_USER="${SUDO_USER:-${USER}}"

# ---- Каталог, из которого запущен скрипт (для поиска .p10k.zsh рядом) ----
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"


# ---- Цветной вывод ----
info()  { printf '\033[1;34m[INFO]\033[0m  %s\n' "$*"; }
ok()    { printf '\033[1;32m[ OK ]\033[0m  %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m  %s\n' "$*"; }
err()   { printf '\033[1;31m[ERR ]\033[0m  %s\n' "$*" >&2; }

# ---- Очистка временных файлов при выходе ----
cleanup() {
    rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

# ---- Не позволяем запускать от root напрямую (без sudo) ----
if [ "$(id -u)" -eq 0 ] && [ -z "${SUDO_USER:-}" ]; then
    err "Не запускайте скрипт от root напрямую (в т.ч. через 'sudo bash ...')."
    err "Запустите как обычный пользователь: bash install-zsh-omz-p10k.sh"
    exit 1
fi

# ---- Проверка зависимостей ----
for cmd in curl unzip fc-cache git; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        err "Не найдена команда '${cmd}'. Установите её и повторите."
        exit 1
    fi
done

# ================= ШРИФТ =================

# ---- Настройка шрифта терминала (только GNOME) ----
configure_gnome_terminal_font() {
    if command -v gsettings >/dev/null 2>&1; then
        if gsettings get org.gnome.desktop.interface monospace-font-name >/dev/null 2>&1; then
            if gsettings set org.gnome.desktop.interface monospace-font-name 'FiraCode Nerd Font 11' 2>/dev/null; then
                ok "Шрифт терминала (GNOME) настроен: FiraCode Nerd Font 11"
            else
                warn "gsettings не сработал — настройте шрифт терминала вручную"
            fi
        else
            warn "gsettings есть, но GNOME-настройки недоступны (не GNOME?)"
            warn "Настройте шрифт терминала вручную: FiraCode Nerd Font 11"
        fi
    else
        warn "gsettings недоступен (не GNOME / нет графической сессии)"
        warn "Настройте шрифт терминала вручную: FiraCode Nerd Font 11"
    fi
}

# ---- Проверка: не установлен ли уже шрифт? (через find, без shopt) ----
# Используем find вместо fc-list | grep, потому что fc-list под set -o pipefail
# возвращает 1 при warning'ах fontconfig, и проверка ложно даёт "не установлен".
if [ -n "$(find "${FONTS_DIR}" -maxdepth 1 -type f \( -name 'FiraCode*.ttf' -o -name 'FiraCode*.otf' \) -print -quit 2>/dev/null)" ]; then
    ok "Шрифт FiraCode Nerd Font уже установлен — пропускаем скачивание"
    info "Установленные варианты:"
    fc-list 2>/dev/null | grep -i "FiraCode Nerd Font" | sed 's/^/    /' || true

    echo
    configure_gnome_terminal_font
    echo
    ok "Шрифт уже установлен (пропущено скачивание)."
else
    # ---- Скачивание ----
    info "Скачивание шрифта ${FONT_ZIP} (${FONT_VERSION})..."
    curl -fL --retry 3 --retry-delay 2 -o "${TMP_DIR}/${FONT_ZIP}" "${FONT_URL}"
    ok "Архив скачан: ${TMP_DIR}/${FONT_ZIP}"

    # ---- Распаковка ----
    info "Распаковка архива..."
    mkdir -p "${TMP_DIR}/extracted"
    unzip -q "${TMP_DIR}/${FONT_ZIP}" -d "${TMP_DIR}/extracted"

    # ---- Копирование шрифтов ----
    info "Копирование шрифтов в ${FONTS_DIR}..."
    mkdir -p "${FONTS_DIR}"

    # Копируем только .ttf и .otf, чтобы не засорять папку README и лицензиями
    find "${TMP_DIR}/extracted" -type f \( -iname '*.ttf' -o -iname '*.otf' \) \
        -exec cp -f {} "${FONTS_DIR}/" \;

    ok "Скопировано файлов: $(find "${TMP_DIR}/extracted" -type f \( -iname '*.ttf' -o -iname '*.otf' \) | wc -l)"

    # ---- Обновление кэша шрифтов ----
    info "Обновление кэша шрифтов (fc-cache)..."
    fc-cache -f >/dev/null 2>&1 || warn "fc-cache завершился с ошибкой — шрифты могут не подхватиться"
    ok "Кэш шрифтов обновлён."

    # ---- Итог ----
    info "Установленные шрифты FiraCode Nerd Font:"
    fc-list 2>/dev/null | grep -i "FiraCode Nerd Font" | sed 's/^/    /' || true

    echo
    configure_gnome_terminal_font
    echo
    ok "Шрифт установлен!"
fi

# ================= ZSH =================

# ---- 1. Установка zsh ----
if command -v zsh >/dev/null 2>&1; then
    ok "zsh уже установлен: $(zsh --version)"
else
    info "Установка zsh через apt..."
    sudo apt update -y
    sudo apt install -y zsh
    ok "zsh установлен: $(zsh --version)"
fi

# ---- 2. Смена оболочки по умолчанию ----
CURRENT_SHELL="$(getent passwd "${TARGET_USER}" | cut -d: -f7)"
if [ "${CURRENT_SHELL}" = "/bin/zsh" ] || [ "${CURRENT_SHELL}" = "/usr/bin/zsh" ]; then
    ok "Оболочка по умолчанию уже zsh (${CURRENT_SHELL})"
else
    info "Смена оболочки по умолчанию для '${TARGET_USER}' на /bin/zsh..."
    # chsh требует пароль пользователя, поэтому запускаем от имени владельца аккаунта
    sudo chsh -s /bin/zsh "${TARGET_USER}"
    ok "Оболочка по умолчанию изменена на /bin/zsh (вступит в силу после повторного входа)"
fi


# ---- 3. Установка Oh My Zsh ----
if [ -d "${HOME}/.oh-my-zsh" ]; then
    ok "Oh My Zsh уже установлен: ${HOME}/.oh-my-zsh"
else
    info "Установка Oh My Zsh..."
    # RUNZSH=no      - не запускать zsh после установки
    # CHSH=no        - не менять оболочку (мы уже сделали это выше)
    # KEEP_ZSHRC=yes - не перезаписывать существующий ~/.zshrc
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL "${OMZ_INSTALL_URL}")"
    ok "Oh My Zsh установлен."
fi


# ---- 4. Клонирование powerlevel10k ----
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}"
THEME_DIR="${ZSH_CUSTOM_DIR}/themes/powerlevel10k"

if [ -d "${THEME_DIR}/.git" ]; then
    ok "powerlevel10k уже склонирован: ${THEME_DIR}"
    info "Обновляем репозиторий темы..."
    git -C "${THEME_DIR}" pull --ff-only || warn "Не удалось обновить powerlevel10k (пропускаем)"
else
    info "Клонирование powerlevel10k в ${THEME_DIR}..."
    mkdir -p "${ZSH_CUSTOM_DIR}/themes"
    git clone --depth=1 "${P10K_REPO}" "${THEME_DIR}"
    ok "powerlevel10k установлен."
fi


# ---- 5. Настройка ZSH_THEME в ~/.zshrc ----
ZSHRC="${HOME}/.zshrc"

if [ ! -f "${ZSHRC}" ]; then
    warn "${ZSHRC} не найден. Создаю минимальный конфиг из шаблона Oh My Zsh..."
    cp "${HOME}/.oh-my-zsh/templates/zshrc.zsh-template" "${ZSHRC}"
fi

# ---- Бэкап .zshrc перед изменениями (страховка от неудачного sed) ----
BACKUP_FILE="${ZSHRC}.bak.$(date +%Y%m%d-%H%M%S)"
cp "${ZSHRC}" "${BACKUP_FILE}"
ok "Бэкап конфига: ${BACKUP_FILE}"

info "Установка ZSH_THEME=\"${ZSH_THEME_NAME}\" в ~/.zshrc..."
if grep -qE '^[[:space:]]*#?[[:space:]]*ZSH_THEME=' "${ZSHRC}"; then
    sed -i -E "s|^[[:space:]]*#?[[:space:]]*ZSH_THEME=.*|ZSH_THEME=\"${ZSH_THEME_NAME}\"|" "${ZSHRC}"
else
    # Строки ZSH_THEME= в конфиге нет — добавляем
    echo "ZSH_THEME=\"${ZSH_THEME_NAME}\"" >> "${ZSHRC}"
fi


# ---- 6. Установка плагинов (идемпотентно) ----
clone_or_pull() {
    local url="$1" dest="$2" name="$3"
    if [ -d "${dest}/.git" ]; then
        ok "Плагин '${name}' уже установлен: ${dest}"
        git -C "${dest}" pull --ff-only -q || warn "Не удалось обновить '${name}' (пропускаем)"
    else
        info "Клонирование плагина '${name}'..."
        mkdir -p "$(dirname "${dest}")"
        git clone --depth=1 "${url}" "${dest}"
        ok "Плагин '${name}' установлен."
    fi
}

clone_or_pull \
    "https://github.com/zsh-users/zsh-syntax-highlighting.git" \
    "${ZSH_CUSTOM_DIR}/plugins/zsh-syntax-highlighting" \
    "zsh-syntax-highlighting"

clone_or_pull \
    "https://github.com/zsh-users/zsh-autosuggestions.git" \
    "${ZSH_CUSTOM_DIR}/plugins/zsh-autosuggestions" \
    "zsh-autosuggestions"


# ---- 7. Прописываем плагины в ~/.zshrc (не ломая существующие) ----
info "Прописываем плагины в ~/.zshrc..."
if grep -qE '^plugins=\(.*zsh-syntax-highlighting' "${ZSHRC}"; then
    ok "Плагины уже прописаны в ~/.zshrc"

elif grep -qE '^plugins=\(' "${ZSHRC}"; then
    # Строка plugins=(...) есть — добавляем в конец списка, НЕ затирая пользовательские
    sed -i -E 's/^plugins=\(([^)]*)\)/plugins=(\1 zsh-syntax-highlighting zsh-autosuggestions)/' "${ZSHRC}"

    # Проверяем, что sed реально сработал (иначе список мог быть на нескольких строках)
    if grep -qE '^plugins=\(.*zsh-syntax-highlighting' "${ZSHRC}"; then
        ok "Плагины добавлены к существующему списку"
    else
        warn "Не удалось обновить plugins=(...) автоматически (возможно, он на нескольких строках)"
        warn "Добавьте вручную в ~/.zshrc: zsh-syntax-highlighting zsh-autosuggestions"
    fi

else
    # Строки plugins=(...) нет — создаём
    echo 'plugins=(git zsh-syntax-highlighting zsh-autosuggestions)' >> "${ZSHRC}"
    ok "Создана строка plugins=(...) с нужными плагинами"
fi


# ---- 8. Добавление загрузки ~/.p10k.zsh (идемпотентно) ----
if grep -q 'p10k.zsh' "${ZSHRC}"; then
    ok "Загрузка ~/.p10k.zsh уже прописана в ~/.zshrc"
else
    echo '[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh' >> "${ZSHRC}"
    ok "Добавлена загрузка ~/.p10k.zsh"
fi


# ---- 9. Копирование готового конфига .p10k.zsh ----
P10K_CONFIG="${HOME}/.p10k.zsh"
# Ищем .p10k.zsh рядом со скриптом (независимо от текущего каталога)
P10K_CONFIG_SRC="${SCRIPT_DIR}/.p10k.zsh"

if [ -f "${P10K_CONFIG}" ]; then
    ok "Конфиг .p10k.zsh уже существует, мастер настройки не запустится."
elif [ -f "${P10K_CONFIG_SRC}" ]; then
    info "Найден готовый конфиг p10k: ${P10K_CONFIG_SRC}"
    # || answer="y" — на случай неинтерактивного запуска (curl | bash, CI) без падения
    read -r -p "Используем готовый конфиг? [Y/n]: " answer || answer="y"

    case "${answer}" in
        [нН]|[nN])
            warn "Готовый конфиг не будет использован."
            ;;
        *)
            info "Копирование готового конфига .p10k.zsh..."
            cp "${P10K_CONFIG_SRC}" "${P10K_CONFIG}"
            ok "Конфиг .p10k.zsh установлен."
            ;;
    esac
else
    warn "Готовый .p10k.zsh не найден: ${P10K_CONFIG_SRC}"
    warn "После установки запустите 'p10k configure' для настройки темы."
fi


# ---- Итог ----
echo
ok "Установка терминала завершена!"
cat <<EOF

    Внимание! Настройки вступят в силу после перезагрузки
    (или после выхода и повторного входа в систему).

    Для настройки внешнего вида p10k запустите:
        p10k configure

    Бэкап вашего .zshrc сохранён в:
        ${BACKUP_FILE}

EOF