# JobBoard FCIM — лабораторная работа L5

Flutter-приложение JobBoard FCIM, подключённое к собственному Python/FastAPI backend.
Backend выбран из переданного примера PAM и расширен сущностями темы: `jobs` и
пользовательскими `applications`. PDF-резюме отправляется через `POST /files`.

## Запуск backend

Из каталога `server` создайте окружение и установите зависимости:

```powershell
py -3 -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python -m app.main
```

Проверка сервера: `http://localhost:8080/health`.

## Запуск Flutter

```powershell
flutter pub get
flutter run
```

Android emulator обращается к хосту через `http://10.0.2.2:8080`; desktop и web —
через `http://localhost:8080`. Для физического устройства задайте адрес компьютера:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

Поток приложения: регистрация/вход → token в `shared_preferences` → список
вакансий с серверным поиском и пагинацией → загрузка PDF-резюме → создание
отклика. Данные offline не кэшируются.

## API темы

- `GET/POST /jobs`, `GET/PUT/DELETE /jobs/{id}` — вакансии.
- `GET/POST /applications`, `GET/PUT/DELETE /applications/{id}` — отклики;
  каждый отклик доступен только создавшему его пользователю.
- `POST /files` — multipart-поле `file`, PDF не больше 5 МБ.

Исходный Python-шаблон поставлен в `server/`; conformance-набор и общая
`openapi.yaml` в переданном архиве отсутствовали.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
