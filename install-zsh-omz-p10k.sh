#!/usr/bin/env bash
#
# Установка шрифта FiraCode Nerd Font + zsh + Oh My Zsh + powerlevel10k
#

set -euo pipefail

# ---- Определение пакетного менеджера ----
if command -v apt-get >/dev/null 2>&1; then
    PKG_MANAGER="apt"
elif command -v dnf >/dev/null 2>&1; then
    PKG_MANAGER="dnf"
elif command -v pacman >/dev/null 2>&1; then
    PKG_MANAGER="pacman"
else
    echo "❌ Ошибка: Не удалось определить пакетный менеджер (поддерживаются apt, dnf, pacman)." >&2
    exit 1
fi

# ---- Параметры скачивания шрифтов ----
FONT_VERSION="v3.5.1"
FONT_NAME="FiraCode"
FONT_ZIP="${FONT_NAME}.zip"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/${FONT_VERSION}/${FONT_ZIP}"
# SHA256 архива (оставьте пустым, чтобы отключить проверку)
# Получить: curl -fsSL "$FONT_URL" | sha256sum
# SHA256 архива FiraCode.zip v3.5.1 (проверка включается автоматически)
FONT_SHA256="239395BAF60C89B2EAF4862B6B09DB0EF95605CD3E8EEF51C00345822A81A665"
FONTS_DIR="${HOME}/.local/share/fonts"
TMP_DIR="$(mktemp -d)"


# ---- Параметры установки p10k и oh-my-zsh----
ZSH_THEME_NAME="powerlevel10k/powerlevel10k"
P10K_REPO="https://github.com/romkatv/powerlevel10k.git"
OMZ_INSTALL_URL="https://raw.github.com/robbyrussell/oh-my-zsh/master/tools/install.sh"
TARGET_USER="${SUDO_USER:-${USER}}"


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

# ---- Показываем строку при ошибке (для отладки) ----
trap 'err "Скрипт прерван на строке $LINENO (код $?)"' ERR

# ---- Не позволяем запускать от root напрямую (без sudo) ----
if [ "$(id -u)" -eq 0 ] && [ -z "${SUDO_USER:-}" ]; then
    err "Не запускайте скрипт от root напрямую (в т.ч. через 'sudo bash ...')."
    err "Запустите как обычный пользователь: bash install-zsh-omz-p10k.sh"
    exit 1
fi

# ---- Функции для работы с пакетами ----
update_package_list() {
    if [ "${PKG_MANAGER}" = "apt" ]; then
        sudo apt-get update -y >/dev/null
    elif [ "${PKG_MANAGER}" = "dnf" ]; then
        sudo dnf check-update >/dev/null 2>&1 || true
    elif [ "${PKG_MANAGER}" = "pacman" ]; then
        sudo pacman -Sy --noconfirm >/dev/null
    fi
}

install_package() {
    local pkg="$1"
    if [ "${PKG_MANAGER}" = "apt" ]; then
        sudo apt-get install -y --no-install-recommends "$pkg" >/dev/null
    elif [ "${PKG_MANAGER}" = "dnf" ]; then
        sudo dnf install -y "$pkg" >/dev/null
    elif [ "${PKG_MANAGER}" = "pacman" ]; then
        sudo pacman -S --noconfirm "$pkg" >/dev/null
    fi
}

# ---- Проверка зависимостей и их установка (sudo тоже) ----
MISSING_DEPS=()
for cmd in curl unzip fc-cache git sudo; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        if [ "${cmd}" = "fc-cache" ]; then
            MISSING_DEPS+=("fontconfig")
        elif [ "${cmd}" = "sudo" ]; then
            MISSING_DEPS+=("sudo")
        else
            MISSING_DEPS+=("${cmd}")
        fi
    fi
done

if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
    info "Установка недостающих зависимостей: ${MISSING_DEPS[*]}..."
    update_package_list
    for pkg in "${MISSING_DEPS[@]}"; do
        install_package "${pkg}"
    done
    ok "Зависимости установлены."
fi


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

# ---- Секция шрифта в отдельной функции (сбой шрифта не валит установку) ----
install_font() (
    set -euo pipefail
    trap 'err "install_font: ошибка на строке $LINENO (код $?)"' ERR

    # Проверка через find: fc-list под set -o pipefail возвращает 1 из-за
    # warning'ов fontconfig, и проверка ложно даёт "не установлен".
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

        # ---- Проверка контрольной суммы (если задана) ----
        if [ -n "${FONT_SHA256}" ]; then
            info "Проверка контрольной суммы..."
            if ! echo "${FONT_SHA256}  ${TMP_DIR}/${FONT_ZIP}" | sha256sum -c - >/dev/null 2>&1; then
                err "Контрольная сумма не совпала — архив повреждён"
                exit 1
            fi
            ok "Контрольная сумма совпала"
        fi

        # ---- Распаковка ----
        info "Распаковка архива..."
        mkdir -p "${TMP_DIR}/extracted"
        unzip -q "${TMP_DIR}/${FONT_ZIP}" -d "${TMP_DIR}/extracted"

        # ---- Копирование шрифтов ----
        info "Копирование шрифтов в ${FONTS_DIR}..."
        mkdir -p "${FONTS_DIR}"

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
)

# ---- Сбой шрифта не валит установку zsh ----
if ! install_font; then
    warn "Не удалось установить шрифт — продолжаем установку zsh без него"
    warn "Установите шрифт вручную: https://github.com/ryanoasis/nerd-fonts/releases"
fi


# ================= ZSH =================

# ---- 1. Установка zsh ----
if command -v zsh >/dev/null 2>&1; then
    ok "zsh уже установлен: $(zsh --version)"
else
    info "Установка zsh через ${PKG_MANAGER}..."
    update_package_list
    install_package "zsh"
    ok "zsh установлен: $(zsh --version)"
fi

# ---- 2. Смена оболочки по умолчанию ----
CURRENT_SHELL="$(getent passwd "${TARGET_USER}" | cut -d: -f7)"
if [ "${CURRENT_SHELL}" = "/bin/zsh" ] || [ "${CURRENT_SHELL}" = "/usr/bin/zsh" ]; then
    ok "Оболочка по умолчанию уже zsh (${CURRENT_SHELL})"
else
    info "Смена оболочки по умолчанию для '${TARGET_USER}' на /bin/zsh..."

    # ---- Страховка — добавляем /bin/zsh в /etc/shells ----
    if ! grep -qx '/bin/zsh' /etc/shells 2>/dev/null; then
        echo '/bin/zsh' | sudo tee -a /etc/shells >/dev/null
    fi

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

# ---- Чистим старые бэкапы .zshrc (оставляем 5 последних) ----
mapfile -t _old_backups < <(find "${HOME}" -maxdepth 1 -type f -name '.zshrc.bak.*' -printf '%f\n' 2>/dev/null | sort -r)
if [ ${#_old_backups[@]} -gt 5 ]; then
    for f in "${_old_backups[@]:5}"; do
        rm -f "${HOME}/${f}"
    done
    ok "Удалено старых бэкапов: $((${#_old_backups[@]} - 5))"
fi

info "Установка ZSH_THEME=\"${ZSH_THEME_NAME}\" в ~/.zshrc..."
if grep -qE '^[[:space:]]*#?[[:space:]]*ZSH_THEME=' "${ZSHRC}"; then
    sed -i -E "s|^[[:space:]]*#?[[:space:]]*ZSH_THEME=.*|ZSH_THEME=\"${ZSH_THEME_NAME}\"|" "${ZSHRC}"
else
    echo "ZSH_THEME=\"${ZSH_THEME_NAME}\"" >> "${ZSHRC}"
fi

# ---- Проверяем, что тема реально установлена ----
if grep -qF "ZSH_THEME=\"${ZSH_THEME_NAME}\"" "${ZSHRC}"; then
    ok "ZSH_THEME=\"${ZSH_THEME_NAME}\" установлен"
else
    warn "Не удалось установить ZSH_THEME — проверьте ~/.zshrc вручную"
    warn "Ожидается строка: ZSH_THEME=\"${ZSH_THEME_NAME}\""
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
    sed -i -E 's/^plugins=\(([^)]*)\)/plugins=(\1 zsh-syntax-highlighting zsh-autosuggestions)/' "${ZSHRC}"

    if grep -qE '^plugins=\(.*zsh-syntax-highlighting' "${ZSHRC}"; then
        ok "Плагины добавлены к существующему списку"
    else
        warn "Не удалось обновить plugins=(...) автоматически (возможно, он на нескольких строках)"
        warn "Добавьте вручную в ~/.zshrc: zsh-syntax-highlighting zsh-autosuggestions"
    fi
else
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
P10K_URL="https://raw.githubusercontent.com/ClimbMunchkin/beautiful-terminal/master/.p10k.zsh"

if [ -f "${P10K_CONFIG}" ]; then
    ok "Конфиг .p10k.zsh уже существует, мастер настройки не запустится."
else
    info "Скачивание готового конфига p10k..."
    if curl -fsSL -o "${TMP_DIR}/.p10k.zsh" "${P10K_URL}"; then

        # Проверяем, можно ли реально открыть /dev/tty (в Docker его нет)
        # По умолчанию читаем из stdin, но если /dev/tty реально доступен — переключаемся на него
        INPUT_SOURCE="/dev/stdin"
        (true < /dev/tty) 2>/dev/null && INPUT_SOURCE="/dev/tty"
        
        read -r -p "Используем готовый конфиг p10k? [Y/n]: " answer < "$INPUT_SOURCE" || answer="y"
        case "${answer}" in
            [нН]|[nN]) warn "Готовый конфиг не будет использован." ;;
            *) 
                cp "${TMP_DIR}/.p10k.zsh" "${P10K_CONFIG}"
                ok "Конфиг .p10k.zsh установлен."
                ;;
        esac
    else
        warn "Не удалось скачать конфиг p10k. Запустите 'p10k configure' после установки."
    fi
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