# 💻 Beautiful Terminal

<p align="center">
  <img src="images/banner.jpg" width="600" alt="Beautiful Terminal" style="max-width: 100%; height: auto;">
</p>

<p align="center">
  <img alt="zsh" src="https://img.shields.io/badge/shell-zsh-blueviolet">
  <img alt="Oh My Zsh" src="https://img.shields.io/badge/framework-Oh%20My%20Zsh-blue">
  <img alt="Powerlevel10k" src="https://img.shields.io/badge/theme-powerlevel10k-purple">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Ubuntu%20%7C%20Debian-orange">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-blue">
  <a href="https://github.com/ClimbMunchkin/beautiful-terminal/actions/workflows/test.yml">
    <img alt="Test Install Script" src="https://github.com/ClimbMunchkin/beautiful-terminal/actions/workflows/test.yml/badge.svg">
  </a>
</p>

<p align="center">
  Установка красивого и быстрого терминала <b>под ключ</b> — одной командой.<br>
  zsh + Oh My Zsh + powerlevel10k + Nerd Font + автодополнение + подсветка синтаксиса.
</p>

<p align="center">
  <a href="#-быстрая-установка"><b>🚀 Установить сейчас</b></a>
  ·
  <a href="#-что-входит"><b>📦 Что входит</b></a>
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

- **Ubuntu / Debian** (или совместимый дистрибутив с `apt`)
- Права `sudo` (для установки zsh и смены оболочки по умолчанию)
- Установленный `git` (устанавливается в команде ниже)

Скрипт сам проверит наличие необходимых утилит: `curl`, `unzip`, `fc-cache`, `git`, `sudo`.

---

## 🚀 Быстрая установка

Скопируйте **одну** команду в терминал и выполните:

```bash
sudo apt update && sudo apt install -y git && cd ~ &&
git clone https://github.com/ClimbMunchkin/beautiful-terminal.git beautiful-terminal &&
bash ~/beautiful-terminal/install-zsh-omz-p10k.sh
```

После завершения **перезагрузитесь** (или выйдите и войдите снова) — настройки вступят в силу.

> ⏱️ Время установки: **~2–3 минуты** (зависит от скорости сети — качается шрифт ~27 MB и репозитории с GitHub).

---

## 🧪 Проверка качества

Скрипт автоматически проверяется при каждом пуше:

| Проверка | Что делает |
|----------|-----------|
| 🔍 **Shellcheck** | Статический анализ bash-кода — ловит типичные ошибки, небезопасные конструкции, опечатки в переменных |
| 🐳 **Установка в `ubuntu:22.04`** | Прогон в чистом контейнере — симуляция установки с нуля |

Если бейдж в самом верху **зелёный** — скрипт гарантированно работает на чистой Ubuntu.

---

## 🔧 Что делает скрипт

### 1. Шрифт FiraCode Nerd Font

- Скачивает архив с GitHub (версия **v3.5.1**)
- **Проверяет SHA256** архива (защита от повреждённого `.zip`)
- Распаковывает и копирует `.ttf`/`.otf` в `~/.local/share/fonts`
- Обновляет кэш шрифтов (`fc-cache`)
- Настраивает моноширинный шрифт терминала в GNOME (**FiraCode Nerd Font 11**)

### 2. zsh

- Устанавливает `zsh` через `apt`, если ещё не установлен
- Добавляет `/bin/zsh` в `/etc/shells` (страховка от отказа `chsh`)
- Меняет оболочку по умолчанию на `/bin/zsh`

### 3. Oh My Zsh

- Устанавливает **без запуска zsh** и **без перезаписи** существующего `~/.zshrc`

### 4. powerlevel10k

- Клонирует тему в `~/.oh-my-zsh/custom/themes/powerlevel10k`
- Обновляет репозиторий, если тема уже установлена

### 5. Конфигурация `~/.zshrc`

- **Создаёт бэкап** `~/.zshrc` перед изменениями
- Устанавливает тему `powerlevel10k/powerlevel10k`
- Подключает плагины `git`, `zsh-syntax-highlighting`, `zsh-autosuggestions` (не затирая пользовательские)
- Добавляет загрузку `~/.p10k.zsh` (если файл существует)
- Проверяет, что `ZSH_THEME` реально установлен

### 6. Готовый конфиг `.p10k.zsh`

- Если в репозитории есть `beautiful-terminal/.p10k.zsh`, скрипт предложит его использовать
- Если конфиг уже существует — мастер настройки не запускается

### 7. Проверки и защита

- **SHA256** для архива шрифта (отключить: `FONT_SHA256=""` в скрипте)
- **Бэкап** `~/.zshrc` перед каждой правкой (откат при проблемах)
- **Автоочистка** старых бэкапов (оставляются 5 последних)
- **`trap ERR`** — при ошибке печатает номер строки
- **Сбой шрифта не валит установку** zsh: `install_font` выполняется в подоболочке, и если что-то пошло не так — установка продолжается без шрифта



## 🎛️ После установки

Настройки вступят в силу после перезагрузки или повторного входа.

Для тонкой настройки внешнего вида темы выполните:

```bash
p10k configure
```

## 🗑️ Как полностью удалить?
Если вы захотите вернуть всё как было (стандартный `bash`, удалить `zsh`, `Oh My Zsh` и шрифты), мы подготовили безопасный скрипт удаления:

```bash
bash ~/beautiful-terminal/uninstall-zsh-omz-p10k.sh
```

---

## 🛠 Решение проблем

### Промпт в «кракозябрах» (□□□□ или ромбики)

Шрифт не применился к терминалу. Проверьте:

```bash
# Шрифт установлен?
fc-list | grep -i firacode

# Если нет — установите вручную
mkdir -p ~/.local/share/fonts
cd /tmp
wget https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/FiraCode.zip
unzip FiraCode.zip -d ~/.local/share/fonts/
fc-cache -f
```

Затем в настройках терминала (**Preferences → Profile → Font**) выберите **FiraCode Nerd Font**.

Для **GNOME Terminal**:

```bash
gsettings set org.gnome.desktop.interface monospace-font-name 'FiraCode Nerd Font 11'
```

Для **Konsole** / **XFCE Terminal** / **Alacritty** / **Kitty** — настройте шрифт в конфиге или GUI.

### `chsh: PAM: Authentication failure`

`chsh` требует ввода пароля. Если скрипт не смог этого сделать, выполните вручную:

```bash
chsh -s /bin/zsh
```

Затем **выйдите и войдите** в систему — смена shell применится.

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

Если нет — добавьте и выполните:

```bash
exec zsh
```

### Плагины не работают

Убедитесь, что они в `plugins=(...)` в `~/.zshrc`:

```bash
grep -A5 "^plugins=" ~/.zshrc
```

И что папки существуют:

```bash
ls ~/.oh-my-zsh/custom/plugins/
# должно быть: zsh-syntax-highlighting  zsh-autosuggestions
```

Если нет — установите:

```bash
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
  ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-autosuggestions.git \
  ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
```

### Промпт тормозит

Проверьте, где узкое место:

```bash
p10k configure
# последний вопрос → «Verbose» или запустите:
zsh -i -c exit
# time покажет, сколько занимает старт
```

Основные причины:
- Медленный `git status` в огромных репозиториях — включите `POWERLEVEL9K_DISABLE_GITSTATUS=true` (или наоборот, используйте `gitstatus` из p10k для скорости)
- Тяжёлые плагины — отключите лишние в `plugins=(...)`
- Сетевые проверки (погода, ping) — уберите из `p10k configure`

### Хочу вернуться на bash

```bash
chsh -s /bin/bash
exec bash
```

`~/.zshrc` и настройки никуда не денутся — можно вернуться обратно.

---

## 📝 Примечания

| Особенность | Детали |
|-------------|--------|
| 🔁 **Идемпотентность** | Скрипт можно запускать повторно — он проверит, что уже установлено, и пропустит лишнее |
| 🛡 **Устойчивость к сбоям** | Сбой скачивания шрифта **не прерывает** установку zsh. Основные компоненты встанут даже при проблемах с интернетом |
| 🔐 **Проверка SHA256** | Архив шрифта сверяется с контрольной суммой — защита от повреждённого `.zip`. Отключить: `FONT_SHA256=""` в скрипте |
| 🧹 **Автоочистка** | Старые `.zshrc.bak.*` удаляются — остаются только 5 последних |
| 🐛 **Отладка** | При ошибке скрипт печатает номер строки (`trap ERR`) |
| 🌍 **Только GNOME** | Настройка шрифта терминала через `gsettings` работает в GNOME. В KDE/XFCE/SSH — настройте вручную |
| 🔄 **Смена shell** | `chsh` вступает в силу только после повторного входа в систему |