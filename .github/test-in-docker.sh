#!/usr/bin/env bash
set -e

# 1. Установка зависимостей
apt-get update
apt-get install -y sudo git curl unzip fontconfig

# 2. Создание пользователя
useradd -m -s /bin/bash testuser
echo "testuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
chown -R testuser:testuser /app

# 3. Функция проверки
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
su - testuser -c "cd /app && yes n | bash install-zsh-omz-p10k.sh"

echo "--- Проверяем результат установки ---"
assert "getent passwd testuser | grep -q /bin/zsh" "Оболочка по умолчанию изменена на /bin/zsh"
assert "[ -d /home/testuser/.oh-my-zsh ]" "Директория Oh My Zsh создана"

# Здесь одинарные кавычки внутри двойных работают идеально
assert "grep -q 'ZSH_THEME=\"powerlevel10k/powerlevel10k\"' /home/testuser/.zshrc" "Тема p10k прописана в .zshrc"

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

if su - testuser -c "! fc-list | grep -qi 'FiraCode Nerd Font'"; then
    echo "✅ [OK] Шрифт FiraCode удален"
else
    echo "❌ [FAIL] Шрифт FiraCode удален"
    exit 1
fi

echo "======================================="
echo "🎉 ВСЕ ТЕСТЫ ПРОЙДЕНЫ УСПЕШНО!"
echo "======================================="
