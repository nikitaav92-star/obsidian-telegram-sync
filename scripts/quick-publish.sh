#!/bin/bash

# Быстрая публикация - запросит токен один раз и сразу опубликует

set -e

cd /home/ubuntu/obsidian-telegram-sync

echo "🚀 Быстрая публикация на GitHub"
echo ""
echo "Для публикации нужен GitHub Personal Access Token"
echo ""
echo "📝 Как получить токен:"
echo "   1. Откройте: https://github.com/settings/tokens/new"
echo "   2. Название: 'Obsidian Sync'"
echo "   3. Права: выберите 'repo' (полный доступ)"
echo "   4. Нажмите 'Generate token'"
echo "   5. Скопируйте токен"
echo ""
read -sp "Вставьте ваш GitHub токен: " GITHUB_TOKEN
echo ""
echo ""

if [ -z "$GITHUB_TOKEN" ]; then
    echo "❌ Токен не введен"
    exit 1
fi

export GITHUB_TOKEN
bash scripts/auto-publish-github.sh

