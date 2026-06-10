# FeelSpectrum

**Мобильный дневник-навигатор для определения спектра эмоций**

FeelSpectrum — приложение, которое помогает пользователям исследовать и понимать свои эмоции через структурированный диалог с AI. Приложение проводит пользователя через 4 шага: телесные ощущения → контекст → разговор с AI → визуализация спектра эмоций.

---

## Содержание

- [Архитектура](#архитектура)
- [Технологический стек](#технологический-стек)
- [Структура проекта](#структура-проекта)
- [API](#api)
- [Модели данных](#модели-данных)
- [Настройка и запуск](#настройка-и-запуск)
- [Конфигурация](#конфигурация)
- [Деплой (Docker)](#деплой-docker)
- [Roadmap](#roadmap)

---

## Архитектура

```
┌─────────────────────────────────────────────────────────┐
│                  Flutter App (Mobile)                   │
│  Шаг 1: Тело  →  Шаг 2: Контекст  →  Шаг 3: Чат  →   │
│  Шаг 4: Результат  |  Дневник                          │
│  BLoC state management                                  │
└──────────────────────┬──────────────────────────────────┘
                       │ HTTP / JWT
                       ▼
┌──────────────────────────────────────────────────────────┐
│              ASP.NET Core 8 Web API                      │
│   AuthController  |  SessionsController                  │
│   AuthService  |  SessionService  |  LlmService          │
│   EF Core + SQLite                                       │
└──────────┬───────────────────────────┬───────────────────┘
           │                           │
    ┌──────▼──────┐            ┌───────▼────────────┐
    │  SQLite DB  │            │  LLM Provider      │
    │  (EF Core)  │            │  Anthropic Claude  │
    └─────────────┘            │  или LM Studio     │
                               └────────────────────┘
```

Бэкенд построен по **Clean Architecture**:

| Слой | Проект | Содержимое |
|------|--------|-----------|
| API | `FeelSpectrum.API` | Controllers, Program.cs, конфигурация |
| Domain | `FeelSpectrum.Core` | Entities, DTOs, Interfaces |
| Infrastructure | `FeelSpectrum.Infrastructure` | EF Core, Repositories, Services |

---

## Технологический стек

### Бэкенд

| Технология | Версия | Роль |
|-----------|--------|------|
| .NET | 8 | Runtime |
| ASP.NET Core | 8 | Web API |
| Entity Framework Core | — | ORM |
| SQLite | — | База данных |
| JWT Bearer | — | Аутентификация |
| Serilog | — | Логирование |
| Swagger / Swashbuckle | — | API документация |

### Фронтенд

| Технология | Роль |
|-----------|------|
| Flutter (Dart 3.0+) | UI фреймворк |
| flutter_bloc | State management |
| Dio | HTTP клиент |
| fl_chart | Визуализация спектра эмоций |
| flutter_secure_storage | Хранение JWT токена |
| Isar | Локальная БД (опционально) |
| Lottie | Анимации |
| Material Design 3 | UI компоненты |

---

## Структура проекта

```
FeelSpectrum/
├── feelspectrum-backend/
│   └── feelspectrum-backend/
│       ├── src/
│       │   ├── FeelSpectrum.API/
│       │   │   ├── Controllers/
│       │   │   │   ├── AuthController.cs
│       │   │   │   └── SessionsController.cs
│       │   │   ├── Program.cs
│       │   │   ├── appsettings.json
│       │   │   └── appsettings.Development.json
│       │   │
│       │   ├── FeelSpectrum.Core/
│       │   │   ├── Entities/
│       │   │   │   └── Session.cs          # Session, Message, EmotionEntry
│       │   │   ├── DTOs/
│       │   │   │   └── Dtos.cs             # Request/Response контракты
│       │   │   └── Interfaces/
│       │   │       └── IServices.cs        # Интерфейсы сервисов
│       │   │
│       │   └── FeelSpectrum.Infrastructure/
│       │       ├── Persistence/
│       │       │   └── AppDbContext.cs
│       │       ├── Repositories/
│       │       │   └── SessionRepository.cs
│       │       └── Services/
│       │           ├── AuthService.cs
│       │           ├── SessionService.cs
│       │           └── LlmService.cs
│       │
│       ├── Dockerfile
│       ├── docker-compose.yml
│       └── FeelSpectrum.sln
│
└── feelspectrum-flutter/
    └── feelspectrum-flutter/
        └── lib/
            ├── main.dart
            ├── app_router.dart
            ├── core/
            │   ├── api/
            │   │   └── api_client.dart
            │   ├── models/
            │   │   └── models.dart
            │   └── theme/
            │       └── app_theme.dart
            └── features/
                ├── home/screens/home_screen.dart
                ├── session/
                │   ├── bloc/session_bloc.dart
                │   └── screens/
                │       ├── body_screen.dart
                │       └── context_screen.dart
                ├── chat/screens/chat_screen.dart
                ├── result/screens/result_screen.dart
                └── diary/
                    ├── bloc/diary_bloc.dart
                    └── screens/diary_screen.dart
```

---

## API

Базовый URL: `http://localhost:5000/api`

Swagger UI: `http://localhost:5000/swagger` (только в Development)

### Аутентификация

| Метод | Endpoint | Auth | Описание |
|-------|----------|------|----------|
| `POST` | `/auth/register` | — | Регистрация, возвращает JWT |
| `POST` | `/auth/login` | — | Вход, возвращает JWT |

**Запрос регистрации/входа:**
```json
{
  "email": "user@example.com",
  "password": "secret",
  "displayName": "Имя"
}
```

**Ответ:**
```json
{
  "token": "eyJhbG...",
  "userId": "guid",
  "displayName": "Имя"
}
```

### Сессии

Все запросы требуют заголовок `Authorization: Bearer <token>`.

| Метод | Endpoint | Описание |
|-------|----------|----------|
| `POST` | `/sessions/start` | Начать сессию, получить первое сообщение AI |
| `POST` | `/sessions/{id}/message` | Отправить сообщение, получить ответ AI |
| `POST` | `/sessions/{id}/finish` | Завершить сессию принудительно |
| `GET` | `/sessions/{id}/result` | Получить результат завершённой сессии |
| `GET` | `/sessions/diary` | Список завершённых сессий пользователя |

**Запрос старта сессии:**
```json
{
  "bodyZone": "грудь",
  "sensations": ["сжатие", "тепло"],
  "bodyDescription": "Чувствую давление в груди",
  "context": "Поспорил с коллегой на работе"
}
```

**Запрос сообщения:**
```json
{
  "content": "Да, мне было обидно"
}
```

**Ответ AI:**
```json
{
  "messageId": "guid",
  "content": "Расскажи подробнее, что именно тебя задело?",
  "options": ["Его слова", "Интонация", "Ситуация в целом"],
  "isFinished": false
}
```

**Результат сессии:**
```json
{
  "sessionId": "guid",
  "summary": "Краткое описание ситуации и эмоций",
  "weatherIcon": "⛈",
  "emotions": [
    { "emotion": "обида", "percentage": 45, "color": "#FF6B6B" },
    { "emotion": "тревога", "percentage": 30, "color": "#9C59FF" },
    { "emotion": "злость", "percentage": 25, "color": "#FF4444" }
  ],
  "finishedAt": "2026-06-10T12:00:00Z"
}
```

---

## Модели данных

### Session

| Поле | Тип | Описание |
|------|-----|----------|
| `Id` | Guid | Уникальный идентификатор |
| `UserId` | string | Ссылка на пользователя |
| `BodyZone` | string | Зона тела (грудь, живот и т.д.) |
| `Sensations` | JSON | Список ощущений |
| `BodyDescription` | string | Описание телесных ощущений |
| `Context` | string | Контекст ситуации |
| `Summary` | string? | Итоговое описание (после завершения) |
| `WeatherIcon` | string? | Иконка погоды-эмоции |
| `Status` | enum | `InProgress`, `Finished`, `Abandoned` |
| `CreatedAt` | DateTime | Дата создания |
| `FinishedAt` | DateTime? | Дата завершения |

### Message

| Поле | Тип | Описание |
|------|-----|----------|
| `Id` | Guid | Уникальный идентификатор |
| `SessionId` | Guid | Ссылка на сессию |
| `Role` | enum | `Bot` или `User` |
| `Content` | string | Текст сообщения |
| `Options` | JSON? | Варианты ответа от AI |
| `CreatedAt` | DateTime | Дата создания |

### EmotionEntry

| Поле | Тип | Описание |
|------|-----|----------|
| `Id` | Guid | Уникальный идентификатор |
| `SessionId` | Guid | Ссылка на сессию |
| `Emotion` | string | Название эмоции |
| `Percentage` | int | Интенсивность (0–100) |
| `Color` | string | HEX цвет для визуализации |

### AppUser (ASP.NET Identity)

| Поле | Тип | Описание |
|------|-----|----------|
| `Id` | string | Уникальный идентификатор |
| `Email` | string | Email пользователя |
| `DisplayName` | string | Отображаемое имя |
| `CreatedAt` | DateTime | Дата регистрации |

---

## Настройка и запуск

### Требования

- .NET 8 SDK
- Flutter 3.x
- Docker (опционально)

### Бэкенд (локально)

```bash
cd feelspectrum-backend/feelspectrum-backend
dotnet restore
dotnet run --project src/FeelSpectrum.API
```

API будет доступен по адресу `http://localhost:5000`.  
База данных SQLite создаётся автоматически при первом запуске (auto-migration).

### Фронтенд

```bash
cd feelspectrum-flutter/feelspectrum-flutter
flutter pub get
flutter run
```

---

## Конфигурация

### appsettings.json (бэкенд)

```json
{
  "JwtSettings": {
    "Secret": "your-secret-key-min-32-chars",
    "Issuer": "FeelSpectrum",
    "Audience": "FeelSpectrumUsers",
    "ExpirationDays": 30
  },
  "LlmSettings": {
    "BaseUrl": "https://api.anthropic.com",
    "ApiKey": "sk-ant-...",
    "Model": "claude-sonnet-4-20250514"
  },
  "ConnectionStrings": {
    "DefaultConnection": "Data Source=feelspectrum.db"
  }
}
```

### Переключение LLM-провайдера

| Провайдер | BaseUrl | Model |
|-----------|---------|-------|
| Anthropic Claude | `https://api.anthropic.com` | `claude-sonnet-4-20250514` |
| LM Studio (локально) | `http://localhost:1234` | любая OpenAI-совместимая модель |

`LlmService` автоматически определяет провайдер по значению `BaseUrl`.

### Переменные окружения (Docker)

```env
JWT_SECRET=your-secret-key-min-32-chars
LLM_API_KEY=sk-ant-...
LLM_BASE_URL=https://api.anthropic.com
LLM_MODEL=claude-sonnet-4-20250514
```

---

## Деплой (Docker)

```bash
cd feelspectrum-backend/feelspectrum-backend

# Сборка и запуск
docker-compose up -d

# Просмотр логов
docker-compose logs -f

# Остановка
docker-compose down
```

`docker-compose.yml` создаёт:
- Контейнер API на порту `5000`
- Volume `db_data` для персистентности SQLite

### Удалённый доступ через ngrok

```bash
ngrok http 5000
```

Полученный HTTPS URL указать как базовый адрес API во Flutter-приложении.

---

## Цветовая схема эмоций

| Эмоция | Цвет | Иконка погоды |
|--------|------|---------------|
| Радость | `#FFD700` | ☀️ |
| Грусть | `#4A90D9` | 🌧️ |
| Страх | `#9C59FF` | 🌫️ |
| Злость | `#FF4444` | ⛈️ |
| Спокойствие | `#4CAF50` | 🌤️ |
| Тревога | `#FF9800` | 🌩️ |
| Обида | `#FF6B6B` | 🌦️ |

Основная палитра приложения: тёмная, фиолетовая (`primary: #7C5CBF`), Material Design 3.

---

## Roadmap

- [ ] График настроения по дням
- [ ] Push-уведомления («Как ты сейчас?»)
- [ ] End-to-end шифрование записей дневника
- [ ] Интеграция Firebase Auth
- [ ] Экспорт дневника в PDF
- [ ] Онбординг (3 экрана)

---

## Лицензия

MIT
