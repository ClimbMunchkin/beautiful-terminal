# 💻 Beautiful Terminal

<p align="center">
  <img src="images/banner.jpg" width="600" alt="Beautiful Terminal" style="max-width: 100%; height: auto;">
</p>

<p align="center">
  <img alt="zsh" src="https://img.shields.io/badge/shell-zsh-blueviolet">
  <img alt="Oh My Zsh" src="https://img.shields.io/badge/framework-Oh%20My%20Zsh-blue">
  <img alt="Powerlevel10k" src="https://img.shields.io/badge/theme-powerlevel10k-purple">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Ubuntu%20%7C%20Debian%20%7C%20Fedora%20%7C%20Arch-orange">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-blue">
  <a href="https://github.com/ClimbMunchkin/beautiful-terminal/actions/workflows/test.yml">
    <img alt="Test Install Script" src="https://github.com/ClimbMunchkin/beautiful-terminal/actions/workflows/test.yml/badge.svg">
  </a>
</p>

<p align="center">
  Кроссплатформенная установка красивого и быстрого терминала <b>под ключ</b>.<br>
  zsh + Oh My Zsh + powerlevel10k + Nerd Font + автодополнение + подсветка синтаксиса.
</p>

<p align="center">
  <a href="#-быстрая-установка"><b>🚀 Установить сейчас</b></a>
  ·
  <a href="#-что-входит"><b>📦 Что входит</b></a>
  ·
  <a href="#-удаление"><b>🗑️ Как удалить</b></a>
  ·
  <a href="#-решение-проблем"><b>🛠 Решение проблем</b></a>
</p>

---

## ✨ Что входит

| Компонент | Что это | Зачем |
|-----------|---------|-------|
| 🔤 **FiraCode Nerd Font** | Шрифт с иконками | Без него `powerlevel10k` покажет «кракозябры» вместо `git`-веток и значков |
| 🐚 **zsh** | Современная оболочка | Умнее `bash`: автодополнение, темы, плагины |
| ⚡ **Oh My Zsh** | Фреймворк для zsh | Управляет конфигом, плагинами и темами |
| 🎨 **powerlevel10k** | Тема для zsh | Быстрая, информативная, легко настраивается |
| 🎯 **zsh-syntax-highlighting** | Плагин | Подсвечивает команды **до** нажатия Enter (зелёный — валидная, красный — опечатка) |
| 💡 **zsh-autosuggestions** | Плагин | Предлагает продолжение из истории — нажмите `→` чтобы принять |
| ⚙️ **Готовый `.p10k.zsh`** | Конфиг темы (опционально) | Красивый вид «из коробки», без ручной настройки |

---

## 📸 Как это выглядит

<p align="center">
  <img src="images/screenshot-prompt.png" width="800" alt="Промпт powerlevel10k" style="max-width: 100%; height: auto;">
  <br><i>Промпт с веткой git, статусом, временем и иконками</i>
</p>

<p align="center">
  <img src="images/screenshot-autosuggest.png" width="800" alt="Автодополнение" style="max-width: 100%; height: auto;">
  <br><i>Автодополнение из истории и подсветка синтаксиса</i>
</p>

<p align="center">
  <img src="images/screenshot-themes.png" width="800" alt="Мастер настройки p10k" style="max-width: 100%; height: auto;">
  <br><i>Мастер <code>p10k configure</code> — 5 минут и тема под вас</i>
</p>

---

## 📋 Требования

- **Ubuntu** (22.04, 24.04, 26.04), **Debian**, **Fedora** или **Arch Linux**.
- Права `sudo` (для установки пакетов и смены оболочки).
- Установленный `git` (нужен только для клонирования репозитория).

> 💡 **Не переживайте о зависимостях:** скрипт сам определит ваш пакетный менеджер (`apt`, `dnf` или `pacman`) и автоматически установит недостающие утилиты (`curl`, `unzip`, `fontconfig` и др.) перед началом работы.

---

## 🚀 Быстрая установка

Скопируйте **одну** команду в терминал и выполните:

```bash
sudo -v && curl -fsSL https://raw.githubusercontent.com/ClimbMunchkin/beautiful-terminal/master/install-zsh-omz-p10k.sh | bash
```

После завершения **перезагрузитесь** (или выйдите и войдите снова) — настройки вступят в силу.

> ⏱️ Время установки: **~1–3 минуты** (зависит от скорости сети — качается шрифт ~27 MB и репозитории с GitHub).

---

## 🧪 Проверка качества (CI)

Скрипт автоматически проверяется при каждом пуше в GitHub Actions:

| Проверка | Что делает |
|----------|-----------|
| 🔍 **Shellcheck** | Статический анализ bash-кода — ловит опечатки и небезопасные конструкции |
| 🐳 **Матричное тестирование** | Скрипт запускается в **6 окружениях**: Ubuntu (22.04, 24.04, 26.04), Debian (stable), Fedora (latest) и Arch Linux. |
| ✅ **Интеграционные тесты** | CI проверяет, что папки создались, тема прописалась, а шрифт виден системе. И что после удаления всё корректно исчезло. |

Если бейдж в самом верху **зелёный** — скрипт гарантированно работает на чистой системе.

---

## 🔧 Что делает скрипт

### 1. Установка зависимостей (Кроссплатформенность)
- Определяет пакетный менеджер (`apt`, `dnf`, `pacman`).
- Проверяет наличие `curl`, `unzip`, `fc-cache`, `git`.
- Если чего-то не хватает — **автоматически устанавливает** нужные пакеты.

### 2. Шрифт FiraCode Nerd Font
- Скачивает архив с GitHub (версия **v3.5.1**).
- **Проверяет SHA256** архива (защита от повреждённого `.zip`).
- Распаковывает и копирует `.ttf`/`.otf` в `~/.local/share/fonts`.
- Обновляет кэш шрифтов (`fc-cache`).
- Настраивает моноширинный шрифт терминала в GNOME (**FiraCode Nerd Font 11**).

### 3. zsh и Oh My Zsh
- Устанавливает `zsh` через системный пакетный менеджер.
- Добавляет `/bin/zsh` в `/etc/shells` (страховка от отказа `chsh`).
- Меняет оболочку по умолчанию на `/bin/zsh`.
- Устанавливает Oh My Zsh **без запуска zsh** и **без перезаписи** существующего `~/.zshrc`.

### 4. powerlevel10k и плагины
- Клонирует тему `powerlevel10k` и обновляет её, если она уже есть.
- Клонирует плагины `zsh-syntax-highlighting` и `zsh-autosuggestions`.

### 5. Конфигурация `~/.zshrc`
- **Создаёт бэкап** `~/.zshrc` перед изменениями.
- Устанавливает тему `powerlevel10k/powerlevel10k`.
- Подключает плагины (не затирая пользовательские).
- Добавляет загрузку `~/.p10k.zsh` (если файл существует).
- Проверяет, что `ZSH_THEME` реально установлен.

### 6. Защита и надёжность
- **Бэкап** `~/.zshrc` перед каждой правкой (откат при проблемах).
- **Автоочистка** старых бэкапов (оставляются 5 последних).
- **`trap ERR`** — при ошибке печатает номер строки.
- **Сбой шрифта не валит установку**: если шрифт не скачается, `zsh` всё равно установится.

---

## 🎛️ После установки

Настройки вступят в силу после перезагрузки или повторного входа.

Для тонкой настройки внешнего вида темы выполните:

```bash
p10k configure
```

---

## 🗑 Удаление (Uninstall)

Если вы захотите вернуть всё как было (стандартный `bash`, удалить `zsh`, `Oh My Zsh` и шрифты), используйте безопасный скрипт удаления:

```bash
sudo -v && curl -fsSL https://raw.githubusercontent.com/ClimbMunchkin/beautiful-terminal/master/uninstall-zsh-omz-p10k.sh | bash
```

**Что он делает:**
- Спрашивает подтверждение.
- Возвращает оболочку `/bin/bash`.
- Удаляет `zsh`, Oh My Zsh, плагины и тему.
- Удаляет шрифты FiraCode.
- Ваш `~/.zshrc` не удаляется навсегда, а переименовывается в `~/.zshrc.uninstalled.bak` (на случай, если вы захотите вернуться).

---

## 🛠 Решение проблем

### Промпт в «кракозябрах» (□□□□ или ромбики)
Шрифт не применился к терминалу. Проверьте:
```bash
fc-list | grep -i firacode
```
Затем в настройках терминала (**Preferences → Profile → Font**) выберите **FiraCode Nerd Font**.

Для **GNOME Terminal**:
```bash
gsettings set org.gnome.desktop.interface monospace-font-name 'FiraCode Nerd Font 11'
```
Для **Konsole** / **XFCE Terminal** / **Alacritty** / **Kitty** — настройте шрифт вручную в конфиге или GUI.

### `chsh: PAM: Authentication failure`
`chsh` требует ввода пароля. Если скрипт не смог этого сделать, выполните вручную:
```bash
chsh -s /bin/zsh
```
Затем **выйдите и войдите** в систему.

### `zsh: command not found: p10k`
Powerlevel10k не подгрузился. Проверьте `~/.zshrc`:
```bash
grep -n "powerlevel10k\|p10k" ~/.zshrc
```
Должны быть строки:
```zsh
ZSH_THEME="powerlevel10k/powerlevel10k"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
```
Если нет — добавьте и выполните `exec zsh`.

### Плагины не работают
Убедитесь, что они в `plugins=(...)` в `~/.zshrc`:
```bash
grep -A5 "^plugins=" ~/.zshrc
```
И что папки существуют: `ls ~/.oh-my-zsh/custom/plugins/`.

### Промпт тормозит
Проверьте, где узкое место:
```bash
p10k configure
# последний вопрос → «Verbose» или запустите:
zsh -i -c exit
```
Основные причины:
- Медленный `git status` в огромных репозиториях — включите `POWERLEVEL9K_DISABLE_GITSTATUS=true`.
- Тяжёлые плагины — отключите лишние в `plugins=(...)`.
- Сетевые проверки (погода, ping) — уберите из `p10k configure`.

---

## 📝 Примечания

| Особенность | Детали |
|-------------|--------|
| 🌍 **Кроссплатформенность** | Поддержка Ubuntu, Debian, Fedora и Arch Linux (автоопределение пакетного менеджера). |
| 🔁 **Идемпотентность** | Скрипт можно запускать повторно — он проверит, что уже установлено, и пропустит лишнее. |
| 🛡 **Устойчивость к сбоям** | Сбой скачивания шрифта **не прерывает** установку zsh. |
| 🔐 **Проверка SHA256** | Архив шрифта сверяется с контрольной суммой. Отключить: `FONT_SHA256=""` в скрипте. |
| 🧹 **Автоочистка** | Старые `.zshrc.bak.*` удаляются — остаются только 5 последних. |
| 🐛 **Отладка** | При ошибке скрипт печатает номер строки (`trap ERR`). |
| 🌍 **Только GNOME** | Настройка шрифта через `gsettings` работает в GNOME. В KDE/XFCE/SSH — настройте вручную. |
| 🔄 **Смена shell** | `chsh` вступает в силу только после повторного входа в систему. |