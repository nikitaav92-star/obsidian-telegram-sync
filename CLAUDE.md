# Project Instructions

## Debug Mode

При команде `debug`, `@debug` или "найди баги":
1. Запустить автономный debug-цикл
2. Workflow: TEST → ANALYZE → FIX → VERIFY → REPEAT
3. Логировать в .debug/DEBUG_LOG.md
4. Остановиться при 0 CRITICAL + 0 HIGH

Параметры:
- `debug formulas` - фокус на формулах и расчётах
- `debug logic` - фокус на логических путях
- `debug data` - фокус на потоках данных
- `debug analyze` - только анализ без исправлений

Полный промпт: ~/.debug-agent/PROMPT.md
