#!/bin/bash

# Попытка полностью автоматической публикации
# Проверяет все возможные способы авторизации

set -e

cd /home/ubuntu/obsidian-telegram-sync

echo "🔍 Поиск способов автоматической авторизации..."
echo ""

# Способ 1: Проверка GH_TOKEN
if [ -n "$GH_TOKEN" ]; then
    echo "✅ Найден GH_TOKEN в переменных окружения"
    export GITHUB_TOKEN="$GH_TOKEN"
    bash scripts/auto-publish-github.sh
    exit 0
fi

# Способ 2: Проверка GITHUB_TOKEN
if [ -n "$GITHUB_TOKEN" ]; then
    echo "✅ Найден GITHUB_TOKEN в переменных окружения"
    bash scripts/auto-publish-github.sh
    exit 0
fi

# Способ 3: Проверка GitHub CLI авторизации
if gh auth status &>/dev/null; then
    echo "✅ GitHub CLI уже авторизован"
    gh repo create obsidian-telegram-sync \
        --public \
        --source=. \
        --remote=origin \
        --description="Записывайте мысли голосом или текстом через Telegram — они автоматически сохраняются в Obsidian" \
        --push
    exit 0
fi

# Способ 4: Попытка использовать сохраненный токен из файла
if [ -f ~/.github_token ] && [ -s ~/.github_token ]; then
    echo "✅ Найден сохраненный токен в ~/.github_token"
    export GITHUB_TOKEN=$(cat ~/.github_token)
    bash scripts/auto-publish-github.sh
    exit 0
fi

# Если ничего не найдено
echo "❌ Не найдено способов автоматической авторизации"
echo ""
echo "Для автоматической публикации нужен GitHub Personal Access Token"
echo ""
echo "Быстрый способ получить токен:"
echo "1. Откройте: https://github.com/settings/tokens/new"
echo "2. Название: 'Obsidian Sync'"
echo "3. Срок действия: 90 дней (или No expiration)"
echo "4. Права: выберите 'repo' (полный доступ к репозиториям)"
echo "5. Нажмите 'Generate token'"
echo "6. Скопируйте токен"
echo ""
echo "Затем выполните одну из команд:"
echo ""
echo "  # Вариант 1: Через переменную окружения"
echo "  export GITHUB_TOKEN=ваш_токен_здесь"
echo "  bash scripts/auto-publish-github.sh"
echo ""
echo "  # Вариант 2: Сохранить токен в файл (для будущего использования)"
echo "  echo 'ваш_токен_здесь' > ~/.github_token"
echo "  chmod 600 ~/.github_token"
echo "  bash scripts/try-auto-publish.sh"
echo ""
echo "  # Вариант 3: Через GitHub CLI (один раз)"
echo "  gh auth login"
echo "  bash scripts/publish-to-github.sh"
echo ""

