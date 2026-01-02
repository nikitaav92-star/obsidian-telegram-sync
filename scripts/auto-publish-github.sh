#!/bin/bash

# Полностью автоматизированная публикация на GitHub
# Использование: GITHUB_TOKEN=your_token bash scripts/auto-publish-github.sh

set -e

REPO_NAME="obsidian-telegram-sync"
REPO_DESC="Записывайте мысли голосом или текстом через Telegram — они автоматически сохраняются в Obsidian"

echo "🚀 Автоматическая публикация на GitHub"
echo ""

# Проверка токена
if [ -z "$GITHUB_TOKEN" ]; then
    echo "❌ GITHUB_TOKEN не установлен"
    echo ""
    echo "Для автоматической публикации нужен GitHub Personal Access Token"
    echo ""
    echo "Создайте токен:"
    echo "1. Перейдите на https://github.com/settings/tokens"
    echo "2. Нажмите 'Generate new token (classic)'"
    echo "3. Выберите scope: 'repo' (полный доступ к репозиториям)"
    echo "4. Скопируйте токен"
    echo ""
    echo "Затем выполните:"
    echo "  export GITHUB_TOKEN=your_token_here"
    echo "  bash scripts/auto-publish-github.sh"
    echo ""
    exit 1
fi

# Проверка существования репозитория через API
echo "🔍 Проверка существования репозитория..."
USERNAME=$(curl -s -H "Authorization: token $GITHUB_TOKEN" https://api.github.com/user | grep -o '"login":"[^"]*' | cut -d'"' -f4)

if [ -z "$USERNAME" ]; then
    echo "❌ Не удалось получить информацию о пользователе. Проверьте токен."
    exit 1
fi

echo "✅ Пользователь: $USERNAME"

# Проверка существования репозитория
REPO_EXISTS=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: token $GITHUB_TOKEN" \
    "https://api.github.com/repos/$USERNAME/$REPO_NAME")

if [ "$REPO_EXISTS" = "200" ]; then
    echo "⚠️  Репозиторий уже существует"
    read -p "Пересоздать? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️  Удаление существующего репозитория..."
        curl -X DELETE -H "Authorization: token $GITHUB_TOKEN" \
            "https://api.github.com/repos/$USERNAME/$REPO_NAME"
        sleep 2
    else
        echo "Используется существующий репозиторий"
        REPO_URL="https://github.com/$USERNAME/$REPO_NAME.git"
    fi
fi

# Создание репозитория, если не существует
if [ "$REPO_EXISTS" != "200" ] || [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "📦 Создание репозитория на GitHub..."
    RESPONSE=$(curl -s -X POST \
        -H "Authorization: token $GITHUB_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"$REPO_NAME\",
            \"description\": \"$REPO_DESC\",
            \"private\": false,
            \"auto_init\": false
        }" \
        "https://api.github.com/user/repos")
    
    REPO_URL=$(echo "$RESPONSE" | grep -o '"clone_url":"[^"]*' | cut -d'"' -f4)
    
    if [ -z "$REPO_URL" ]; then
        echo "❌ Ошибка при создании репозитория:"
        echo "$RESPONSE" | head -20
        exit 1
    fi
    
    echo "✅ Репозиторий создан: $REPO_URL"
fi

# Настройка git remote
cd /home/ubuntu/obsidian-telegram-sync

if git remote get-url origin &>/dev/null; then
    echo "🔄 Обновление remote origin..."
    git remote set-url origin "$REPO_URL"
else
    echo "➕ Добавление remote origin..."
    git remote add origin "$REPO_URL"
fi

# Настройка git user (если не настроен)
if ! git config user.name &>/dev/null; then
    git config user.name "$USERNAME"
fi

if ! git config user.email &>/dev/null; then
    git config user.email "${USERNAME}@users.noreply.github.com"
fi

# Отправка кода
echo "📤 Отправка кода на GitHub..."
git push -u origin main --force 2>&1 | grep -v "warning: redirecting to" || true

echo ""
echo "✅ Готово! Репозиторий опубликован:"
echo "   🔗 https://github.com/$USERNAME/$REPO_NAME"
echo "   📋 Clone: $REPO_URL"
echo ""

