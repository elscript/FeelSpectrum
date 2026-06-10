# FeelSpectrum 🌈

> Мобильный дневник-навигатор для определения спектра эмоций через структурированный диалог с LLM.

## Архитектура

```
Flutter App  ←→  C# .NET 8 API  ←→  LLM (Anthropic / LM Studio)
                      ↕
                  SQLite (EF Core)
```

## Структура репозитория

```
feelspectrum-backend/
├── src/
│   ├── FeelSpectrum.API/           # Контроллеры, Program.cs, конфигурация
│   ├── FeelSpectrum.Core/          # Сущности, интерфейсы, DTO
│   └── FeelSpectrum.Infrastructure/ # EF Core, сервисы, LLM-клиент
├── Dockerfile
└── docker-compose.yml

feelspectrum-flutter/
├── lib/
│   ├── core/
│   │   ├── api/        # ApiClient (Dio)
│   │   ├── models/     # DTO-модели
│   │   └── theme/      # AppTheme
│   ├── features/
│   │   ├── home/       # Главный экран
│   │   ├── session/    # BLoC + экраны шагов 1–2 (Тело, Контекст)
│   │   ├── chat/       # Экран диалога (шаг 3)
│   │   ├── result/     # Экран спектра (шаг 4)
│   │   └── diary/      # Дневник
│   ├── app_router.dart # Навигация по шагам
│   └── main.dart
└── pubspec.yaml
```

---

## Быстрый старт — Бэкенд

### Вариант A: dotnet run (для разработки)

```bash
cd feelspectrum-backend/src/FeelSpectrum.API

# Настрой appsettings.Development.json:
# Llm:BaseUrl = http://localhost:1234  (LM Studio)
# или оставь Anthropic и вставь ключ в Llm:ApiKey

dotnet run
# → http://localhost:5000
# → Swagger UI: http://localhost:5000/swagger
```

### Вариант B: Docker (для продакшна / VPS)

```bash
cd feelspectrum-backend

# Создай .env файл:
echo "JWT_SECRET=твой_длинный_секрет_минимум_32_символа" > .env
echo "LLM_API_KEY=sk-ant-xxxxxxxx" >> .env
echo "LLM_BASE_URL=https://api.anthropic.com" >> .env

docker compose up -d
```

### Использование с LM Studio (локальная модель)

1. Установи [LM Studio](https://lmstudio.ai), загрузи модель (рекомендуется 16B+)
2. Запусти Local Server в LM Studio (порт 1234)
3. Для удалённого доступа с телефона: используй [ngrok](https://ngrok.com)
   ```bash
   ngrok http 1234
   ```
4. Укажи ngrok URL в `Llm:BaseUrl` и обнови `ApiClient.dart` в Flutter

### Первая миграция БД

```bash
cd src/FeelSpectrum.API
dotnet ef migrations add InitialCreate --project ../FeelSpectrum.Infrastructure
dotnet ef database update
```

---

## API эндпоинты

| Метод | Путь | Описание |
|-------|------|----------|
| POST | `/api/auth/register` | Регистрация |
| POST | `/api/auth/login` | Вход, получение JWT |
| POST | `/api/sessions/start` | Начать сессию навигации |
| POST | `/api/sessions/{id}/message` | Отправить сообщение навигатору |
| POST | `/api/sessions/{id}/finish` | Завершить, получить спектр |
| GET  | `/api/sessions/{id}/result` | Результат сессии |
| GET  | `/api/sessions/diary` | Список завершённых сессий |

Все `/api/sessions/*` требуют `Authorization: Bearer <JWT>`.

---

## Быстрый старт — Flutter

```bash
cd feelspectrum-flutter

# Установи зависимости
flutter pub get

# Генерация Isar-схем (если используется локальное хранилище)
dart run build_runner build

# Укажи URL бэкенда в lib/core/api/api_client.dart:
# static const String _baseUrl = 'http://YOUR_IP:5000/api';
# Для эмулятора Android: http://10.0.2.2:5000/api
# Для физического устройства: IP вашей машины в локальной сети

flutter run
```

### Зависимости Flutter

| Пакет | Назначение |
|-------|-----------|
| `flutter_bloc` | State management |
| `dio` | HTTP клиент |
| `fl_chart` | Диаграмма спектра |
| `flutter_secure_storage` | Хранение JWT |
| `isar` | Локальная БД |
| `lottie` | Анимации |
| `intl` | Форматирование дат |

---

## Конфигурация LLM

Бэкенд поддерживает два режима через `appsettings.json`:

**Anthropic API (облако):**
```json
{
  "Llm": {
    "BaseUrl": "https://api.anthropic.com",
    "ApiKey": "sk-ant-...",
    "Model": "claude-sonnet-4-20250514"
  }
}
```

**LM Studio (локальная модель):**
```json
{
  "Llm": {
    "BaseUrl": "http://localhost:1234",
    "ApiKey": "not-needed",
    "Model": "local-model"
  }
}
```

LM Studio совместима с OpenAI API — `LlmService` автоматически определяет тип по `BaseUrl`.

---

## Дорожная карта (v2)

- [ ] Трекинг настроения по дням (графики)
- [ ] Push-уведомления «Как ты сейчас?»
- [ ] E2E шифрование записей дневника
- [ ] Firebase Auth вместо собственного JWT
- [ ] Экспорт дневника в PDF
- [ ] Онбординг (3 экрана с философией)
