#!/bin/bash

# Скрипт для публикации проекта на GitHub
# Использование: bash scripts/publish-to-github.sh

set -e

echo "🚀 Публикация Obsidian Telegram Sync на GitHub"
echo ""

# Проверка авторизации GitHub CLI
if ! gh auth status &>/dev/null; then
    echo "❌ GitHub CLI не авторизован"
    echo ""
    echo "Выберите способ авторизации:"
    echo ""
    echo "Вариант 1: Интерактивная авторизация (рекомендуется)"
    echo "  gh auth login"
    echo ""
    echo "Вариант 2: Через токен"
    echo "  export GH_TOKEN=your_github_token"
    echo "  gh auth login --with-token <<< \$GH_TOKEN"
    echo ""
    echo "Вариант 3: Создать репозиторий вручную"
    echo "  1. Перейдите на https://github.com/new"
    echo "  2. Создайте репозиторий 'obsidian-telegram-sync' (публичный)"
    echo "  3. Выполните команды ниже:"
    echo ""
    echo "     git remote add origin https://github.com/YOUR_USERNAME/obsidian-telegram-sync.git"
    echo "     git push -u origin main"
    echo ""
    exit 1
fi

echo "✅ GitHub CLI авторизован"
echo ""

# Проверка существования remote
if git remote get-url origin &>/dev/null; then
    echo "⚠️  Remote 'origin' уже настроен:"
    git remote get-url origin
    read -p "Перезаписать? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git remote remove origin
    else
        echo "Используется существующий remote"
        git push -u origin main
        exit 0
    fi
fi

# Создание репозитория
echo "📦 Создание репозитория на GitHub..."
gh repo create obsidian-telegram-sync \
    --public \
    --source=. \
    --remote=origin \
    --description="Записывайте мысли голосом или текстом через Telegram — они автоматически сохраняются в Obsidian" \
    --homepage="" \
    --push

echo ""
echo "✅ Репозиторий создан и код отправлен!"
echo ""
echo "🔗 Ссылка на репозиторий:"
gh repo view --web

echo ""
echo "📋 Данные репозитория:"
echo "  Название: obsidian-telegram-sync"
echo "  URL: $(gh repo view --json url -q .url)"
echo "  Клонирование: git clone $(gh repo view --json cloneUrl -q .cloneUrl)"
echo ""

