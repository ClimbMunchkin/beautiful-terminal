#!/usr/bin/env bash
set -e

# Отключаем интерактивные вопросы (ускоряет работу apt)
export DEBIAN_FRONTEND=noninteractive

echo "=== Установка зависимостей ==="
if command -v apt-get >/dev/null 2>&1; then
    # Ubuntu/Debian
    # Ускоряем apt, отключая рекомендации
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends ca-certificates sudo git curl unzip fontconfig passwd util-linux
elif command -v dnf >/dev/null 2>&1; then
    # Fedora
    dnf install -y sudo git curl unzip fontconfig shadow-utils util-linux
elif command -v pacman >/dev/null 2>&1; then
    # Arch Linux
    pacman -Sy --noconfirm
    pacman -S --noconfirm sudo git curl unzip fontconfig shadow util-linux
fi

echo "=== Создание тестового пользователя ==="
useradd -m -s /bin/bash testuser
echo "testuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
chown -R testuser:testuser /app

# Функция проверки
assert() {
  if eval "$1"; then
    echo "✅ [OK] $2"
  else
    echo "❌ [FAIL] $2"
    exit 1
  fi
}

echo "======================================="
echo "=== ЭТАП 1: ТЕСТ УСТАНОВКИ ==="
echo "======================================="
# Передаем 'y', чтобы скрипт скачал и применил .p10k.zsh
su - testuser -c "cd /app && yes y | bash install-zsh-omz-p10k.sh"

echo "--- Проверяем результат установки ---"
assert "getent passwd testuser | grep -q /bin/zsh" "Оболочка по умолчанию изменена на /bin/zsh"
assert "[ -d /home/testuser/.oh-my-zsh ]" "Директория Oh My Zsh создана"
assert "grep -q 'ZSH_THEME=\"powerlevel10k/powerlevel10k\"' /home/testuser/.zshrc" "Тема p10k прописана в .zshrc"

# НОВАЯ ПРОВЕРКА: убеждаемся, что конфиг скачался и лежит на месте
assert "[ -f /home/testuser/.p10k.zsh ]" "Кастомный конфиг .p10k.zsh скачан и установлен"


if su - testuser -c "fc-list | grep -qi 'FiraCode Nerd Font'"; then
    echo "✅ [OK] Шрифт FiraCode Nerd Font установлен"
else
    echo "❌ [FAIL] Шрифт FiraCode Nerd Font установлен"
    exit 1
fi

echo "======================================="
echo "=== ЭТАП 2: ТЕСТ УДАЛЕНИЯ ==="
echo "======================================="
su - testuser -c "cd /app && yes y | bash uninstall-zsh-omz-p10k.sh"

echo "--- Проверяем результат удаления ---"
assert "getent passwd testuser | grep -q /bin/bash" "Оболочка по умолчанию возвращена на /bin/bash"
assert "[ ! -d /home/testuser/.oh-my-zsh ]" "Директория Oh My Zsh удалена"
assert "[ ! -f /home/testuser/.zshrc ]" "Файл .zshrc удален"

# НОВАЯ ПРОВЕРКА: убеждаемся, что стерли конфиг
assert "[ ! -f /home/testuser/.p10k.zsh ]" "Конфиг .p10k.zsh удален"

if su - testuser -c "! fc-list | grep -qi 'FiraCode Nerd Font'"; then
    echo "✅ [OK] Шрифт FiraCode удален"
else
    echo "❌ [FAIL] Шрифт FiraCode удален"
    exit 1
fi

echo "======================================="
echo "🎉 ВСЕ ТЕСТЫ ПРОЙДЕНЫ УСПЕШНО!"
echo "======================================="