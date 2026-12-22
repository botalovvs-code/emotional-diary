# Эмоциональный дневник — MVP (этапы 1–3: ядро, UI, Firebase и CI/CD)

MVP приложения «Эмоциональный дневник» на Flutter: пользователь записывает эмоцию,
её интенсивность и заметку, просматривает журнал и недельный отчёт. Внутри —
feature-based Clean Architecture, drift/SQLite, Riverpod, локализация EN / RU / UK,
Material 3 интерфейс со светлой и тёмной темой, Firebase Analytics / Crashlytics с
условной инициализацией, GitHub Actions CI/CD, релизная сборка и Fastlane.

> **Сделаны этапы 1–3:** ядро, UI, аналитика, мониторинг ошибок и CI/CD.
> Firebase и подпись релизов опциональны: без конфигурации и секретов приложение,
> тесты и публичный CI работают без ошибок.

**Демо:** [emotional-diary-production.up.railway.app](https://emotional-diary-production.up.railway.app) ·
**CI:** [![Flutter CI](https://github.com/botalovvs-code/emotional-diary/actions/workflows/flutter-ci.yml/badge.svg?branch=main)](https://github.com/botalovvs-code/emotional-diary/actions/workflows/flutter-ci.yml) ·
**Безопасность:** [SECURITY.md](SECURITY.md)

## Демо и деплой на Railway

Web-версия опубликована на Railway как статический **Website** (Railway раздаёт
`build/web` с edge; серверная БД не нужна — записи хранятся в браузере
пользователя через IndexedDB/OPFS). Исходники: [github.com/botalovvs-code/emotional-diary](https://github.com/botalovvs-code/emotional-diary).

Обновление сайта из корня проекта (нужен [Railway CLI](https://docs.railway.com/cli) и `railway login`):

```bash
flutter build web --release
# с Firebase Analytics на web: flutter build web --release --dart-define-from-file=.env
railway up build/web --path-as-root --no-gitignore --website --service emotional-diary -y
```

- `--no-gitignore` обязателен, потому что `build/` игнорируется Git.
- `FIREBASE_WEB_*` передаются на этапе сборки (`.env` / `--dart-define-from-file`),
  а не через переменные Railway: без них приложение работает с no-op телеметрией.
- Публичный CI (`.github/workflows/flutter-ci.yml`) работает без секретов;
  секреты подписи и Firebase нужны только для релизного workflow
  (`.github/workflows/flutter-release.yml`).

## Скриншоты

Сняты с реальной release-сборки Flutter Web (Chrome, ширина 390 dp, локаль `ru-RU`,
DPR 2). Отчёт снят во viewport 390×1180, чтобы на одном изображении поместились все
карточки. Настройки показывают состояние телеметрии без Firebase-конфигурации.

| Журнал | Новая запись | Отчёт за неделю |
|:---:|:---:|:---:|
| <img src="docs/screenshots/03_journal.png" width="260" alt="Журнал с записями"> | <img src="docs/screenshots/02_add_mood.png" width="260" alt="Экран добавления записи"> | <img src="docs/screenshots/04_weekly_report.png" width="260" alt="Недельный отчёт с диаграммой"> |

| Тёмная тема (авто) | Пустой журнал | Настройки / телеметрия |
|:---:|:---:|:---:|
| <img src="docs/screenshots/05_journal_dark.png" width="220" alt="Журнал в тёмной теме"> | <img src="docs/screenshots/01_journal_empty.png" width="220" alt="Пустой журнал с кнопкой добавления"> | <img src="docs/screenshots/06_settings.png" width="220" alt="Экран настроек с телеметрией и кнопкой вызова ошибки"> |

## Что реализовано

### Этап 3 — Firebase, мониторинг, CI/CD

| Что | Где |
| --- | --- |
| `AnalyticsService` (абстракция), `FirebaseAnalyticsService`, `NoOpAnalyticsService`, события и параметры | `lib/core/analytics/analytics_service.dart` |
| `CrashReporter` (абстракция), `FirebaseCrashReporter`, `NoOpCrashReporter`, глобальные обработчики `FlutterError.onError` и `PlatformDispatcher.onError` | `lib/core/crash_reporting/crash_reporter.dart` |
| Условная инициализация Firebase до `runApp`, выбор no-op реализаций, настройка Crashlytics | `lib/core/firebase/firebase_bootstrap.dart`, `lib/main.dart` |
| Шаблон `DefaultFirebaseOptions` (web — dart-defines, native — конфигурационные файлы; перезаписывается `flutterfire configure`) | `lib/firebase_options.dart` |
| События: `app_opened`, `mood_added` (`emotion`, `intensity`), `mood_deleted`, `weekly_report_viewed` | `home_screen.dart`, `add_mood_screen.dart`, `journal_screen.dart` |
| Экран настроек: статусы Analytics/Crashlytics и кнопка «Вызвать ошибку» (нефатальная ошибка в Crashlytics) | `lib/features/settings/presentation/screens/settings_screen.dart` |
| CI: `analyze`, `test`, `build web --release`, artifact `build/web` | `.github/workflows/flutter-ci.yml` |
| Release workflow: APK и подписанный IPA по тегу `v*`, GitHub Release | `.github/workflows/flutter-release.yml` |
| Fastlane lanes `beta_android` (Firebase App Distribution) и `beta_ios` (TestFlight) | `fastlane/Fastfile`, `fastlane/README.md`, `Gemfile` |
| Примеры переменных окружения | `.env.example` |
| Пошаговая настройка Firebase | `docs/firebase-setup.md` |

### Этап 2 — UI

| Что | Где |
| --- | --- |
| Точка входа: `FirebaseBootstrap.initialize()`, `ProviderScope` с override репозитория и телеметрии, `MaterialApp` с локализацией и темами | `lib/main.dart`, `lib/app/emotional_diary_app.dart` |
| Material 3 темы (light / dark, `ThemeMode.system`): `ColorScheme.fromSeed`, `CardThemeData`, `ElevatedButtonThemeData`, `SliderThemeData`, `InputDecorationTheme`, `NavigationBarThemeData`, `SnackBarThemeData`, `DialogThemeData` | `lib/app/theme.dart` |
| `HomeScreen`: `NavigationBar` с 3 вкладками, `IndexedStack`, AppBar с настройками, SnackBar после сохранения | `lib/features/mood/presentation/screens/home_screen.dart` |
| `AddMoodScreen`: сетка 2×4, Slider 1–10, TextField `maxLength: 200`, disabled Save, сброс формы | `lib/features/mood/presentation/screens/add_mood_screen.dart` |
| `JournalScreen`: список, empty state, pull-to-refresh, удаление с подтверждением | `lib/features/mood/presentation/screens/journal_screen.dart` |
| `WeeklyReportScreen`: BarChart (`fl_chart`) на 8 столбцов, счётчики, средняя интенсивность, доминирующая эмоция | `lib/features/mood/presentation/screens/weekly_report_screen.dart` |
| Переиспользуемые виджеты: `MoodEntryCard`, `WeeklyBarChart`, `EmotionAvatar`, `EmptyState`, `ErrorView` | `lib/features/mood/presentation/widgets/` |
| Emoji и акцентные цвета эмоций | `lib/features/mood/presentation/theme/emotion_visuals.dart` |
| Локализованные даты и период недели через `intl` | `lib/features/mood/presentation/utils/date_time_formatting.dart` |
| Строки EN / RU / UK (все тексты интерфейса, ошибки, диалоги, tooltip’ы) | `lib/l10n/arb/*.arb`, `lib/l10n/generated/` |
| Платформы Android, iOS, Web | `android/`, `ios/`, `web/` |
| Скриншоты | `docs/screenshots/` |

### Этап 1 — ядро (контракт сохранён)

| Что | Где |
| --- | --- |
| `Emotion` (8 значений), `MoodEntry` (id, emotion, intensity 1–10, note, timestamp) | `lib/features/mood/domain/entities/` |
| `WeeklyStats`: календарная неделя ПН–ВС, счётчики, среднее, доминирующая эмоция | `lib/features/mood/domain/entities/weekly_stats.dart` |
| `MoodRepository` (абстракция) | `lib/features/mood/domain/repositories/mood_repository.dart` |
| `DriftMoodRepository` + маппер строк drift | `lib/features/mood/data/` |
| Таблица `mood_entries`, миграция v1, индекс, CHECK 1–10 | `lib/core/database/` |
| Riverpod: `appDatabaseProvider`, `repositoryProvider`, `entriesProvider`, `weeklyStatsProvider` | `lib/features/mood/presentation/providers/mood_providers.dart` |
| Публичный barrel | `lib/emotional_diary.dart` |

Стек и версии, на которых проект проверен:

- Flutter **3.50.3** (stable), Dart **3.14.3**; в `pubspec.yaml` — `sdk: ^3.13.0`;
- `flutter_riverpod ^3.5.0`;
- `drift ^2.36.0`, `drift_flutter ^0.3.1` (SQLite; на web — `sqlite3.wasm` + `drift_worker.js`);
- `fl_chart ^1.3.2` — столбчатая диаграмма отчёта;
- `firebase_core ^5.3.0`, `firebase_analytics ^13.2.0`, `firebase_crashlytics ^6.2.0`;
- `material_ui ^1.14.0` — Material 3 (в Flutter 3.47+ `flutter/material.dart` объявлен
  устаревшим, поэтому UI импортирует `package:material_ui/material_ui.dart`);
- `intl ^0.20.3`, `flutter_localizations` — ARB-локализация и форматирование дат;
- `mocktail ^1.0.5` — мок `FirebaseAnalytics` / `FirebaseCrashlytics` в unit-тестах;
- `flutter_lints ^6.0.0` + строгие настройки анализатора.

## Firebase

### Условная инициализация

`main()` вызывает `FirebaseBootstrap.initialize()` **до** `runApp` и передаёт
полученные `AnalyticsService` и `CrashReporter` в `ProviderScope`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final telemetry = await FirebaseBootstrap.initialize();
  runApp(ProviderScope(
    overrides: [
      analyticsServiceProvider.overrideWithValue(telemetry.analytics),
      crashReporterProvider.overrideWithValue(telemetry.crashReporter),
      repositoryProvider.overrideWith(
        (ref) => DriftMoodRepository(ref.watch(appDatabaseProvider)),
      ),
    ],
    child: const EmotionalDiaryApp(),
  ));
}
```

Правила инициализации:

| Ситуация | Поведение |
| --- | --- |
| `--dart-define=FIREBASE_ENABLED=false` | Firebase не инициализируется, телеметрия отключена |
| Web без `FIREBASE_WEB_*` (локально, в тестах, в публичном CI) | Firebase не инициализируется, `NoOpAnalyticsService` / `NoOpCrashReporter` |
| Web со всеми обязательными `FIREBASE_WEB_*` | `Firebase.initializeApp(options: ...)`, работает Analytics; Crashlytics пропускается (нет Flutter Web плагина) |
| Android/iOS без конфигурационных файлов | `Firebase.initializeApp()` выбрасывает ошибку, она перехватывается, приложение работает с no-op телеметрией |
| Android с `android/app/google-services.json` | Firebase инициализируется; Analytics + Crashlytics активны |
| iOS с `GoogleService-Info.plist` в target `Runner` | Firebase инициализируется; Analytics + Crashlytics активны |
| После `flutterfire configure` | Шаблон `lib/firebase_options.dart` перезаписывается реальными (несекретными) опциями; приложение автоматически использует их на всех платформах |
| Unit/widget-тесты | Firebase не вызывается; провайдеры по умолчанию — no-op, тесты подменяют их записывающими fakes или mocktail-моками |

Ключи не хардкодятся в исходниках: web-значения приходят из dart-defines
(`--dart-define-from-file=.env`), нативные файлы и `.env` перечислены в
`.gitignore`. Подробная пошаговая инструкция — в
[`docs/firebase-setup.md`](docs/firebase-setup.md).

### События Analytics

Все вызовы идут через абстракцию `AnalyticsService` (`analyticsServiceProvider`):

| Событие | Когда | Параметры |
| --- | --- | --- |
| `app_opened` | `HomeScreen.initState` (один раз при создании домашнего экрана) | — |
| `mood_added` | `AddMoodScreen` после успешного `repository.addEntry` | `emotion` — `Emotion.name` (`happy`, `sad`, …), `intensity` — целое 1–10 |
| `mood_deleted` | `JournalScreen` после подтверждённого успешного удаления | — |
| `weekly_report_viewed` | `HomeScreen` при переходе на вкладку «Отчёт» (и при старте с `initialIndex: 1`), но не при перестройках offstage-экрана | — |

Текст заметки в Analytics не отправляется. Если Firebase не активен, вызывается
`NoOpAnalyticsService`; если `logEvent` вернёт ошибку, она не ломает UI.

### Crashlytics и мониторинг ошибок

- `FirebaseBootstrap` при активном Crashlytics вызывает
  `configureGlobalErrorHandlers`:
  - `FlutterError.onError` сохраняет прежний обработчик (лог/red screen в debug) и
    отправляет ошибку через `CrashReporter.recordError(..., fatal: false)`;
  - `PlatformDispatcher.instance.onError` отправляет необработанные асинхронные
    ошибки с `fatal: true` и возвращает `true`.
- `FirebaseCrashReporter.recordError` вызывает
  `FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: ..., fatal: ...)`.
- Перехваченные ошибки сохранения и удаления записи логируются как нефатальные с
  причинами `add_mood_failed` и `delete_mood_failed`.
- В настройках (иконка шестерёнки в AppBar) отображаются статусы Analytics и
  Crashlytics («Подключено» / «Не настроено») и кнопка **«Вызвать ошибку»**:
  после подтверждения она отправляет нефатальный `StateError` с причиной
  `settings_test_error` и показывает SnackBar. Без Firebase кнопка безопасно
  показывает сообщение «Crashlytics не настроен…».
- Локально без Firebase `NoOpCrashReporter` ничего не отправляет и не меняет
  глобальные обработчики ошибок.

## CI/CD

### Workflow

| Workflow | Триггеры | Что делает | Секреты |
| --- | --- | --- | --- |
| `.github/workflows/flutter-ci.yml` | `push` в `main`, любой `pull_request` | `checkout` → `subosito/flutter-action@v2` (Flutter 3.50.3) → `flutter pub get` → `flutter analyze` → `flutter test` → `flutter build web --release` → upload artifact `web-build` (`build/web`, 7 дней) | **не требуются** |
| `.github/workflows/flutter-release.yml` | push тега `v*` | готовит версию из тега; собирает Android APK (с подписью, если есть секреты, иначе debug-подписанный с предупреждением); собирает подписанный iOS IPA, если заданы iOS-секреты; создаёт GitHub Release и прикладывает APK/IPA | опциональные, см. ниже |

`flutter-ci.yml` не использует Firebase-переменные: `FirebaseBootstrap` видит
пустые web-опции и собирает приложение с no-op телеметрией. Публичный форк/PR
проходят CI без секретов. `actionlint` и `flutter analyze` не требуют сетевых
ключей; `flutter test` использует in-memory SQLite.

`flutter-release.yml`:

- **Android** (`ubuntu-latest`, Java 17): если задан `ANDROID_KEYSTORE_BASE64`,
  keystore декодируется в `android/app/upload-keystore.jks`, создаётся
  `android/key.properties` → APK подписывается release-ключом. Без секрета Gradle
  использует debug-ключ (предупреждение в логе; для стора такой APK не подходит).
  Если задан `GOOGLE_SERVICES_JSON`, файл восстанавливается в
  `android/app/google-services.json`, и Firebase включается в релизной сборке.
- **iOS** (`macos-latest`): job запускается только при наличии
  `IOS_CERTIFICATE_P12_BASE64`, `IOS_CERTIFICATE_PASSWORD`,
  `IOS_PROVISIONING_PROFILE_BASE64`, `IOS_TEAM_ID`. Сертификат и профиль
  импортируются во временную keychain, генерируется `ios/ExportOptions.plist`,
  выполняется `flutter build ipa --release`, IPA прикладывается к артефактам.
  Bundle ID по умолчанию — `com.example.emotionalDiary`; переопределяется
  переменной репозитория `IOS_BUNDLE_ID` (Settings → Variables).
- **Release job**: скачивает артефакты и через `softprops/action-gh-release@v2`
  создаёт/обновляет GitHub Release для тега с автоматическими release notes.
  Если iOS-job пропущен (нет секретов), релиз всё равно публикуется с Android APK.

Секреты release workflow (все необязательны для публичного репозитория):

| Секрет | Назначение |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | base64 `.jks` keystore |
| `ANDROID_KEYSTORE_PASSWORD` | пароль keystore |
| `ANDROID_KEY_ALIAS` | alias ключа |
| `ANDROID_KEY_PASSWORD` | пароль ключа |
| `GOOGLE_SERVICES_JSON` | JSON-содержимое `google-services.json` (опционально) |
| `IOS_CERTIFICATE_P12_BASE64` | base64 distribution-сертификата `.p12` |
| `IOS_CERTIFICATE_PASSWORD` | пароль `.p12` |
| `IOS_PROVISIONING_PROFILE_BASE64` | base64 App Store provisioning profile |
| `IOS_TEAM_ID` | Apple Team ID |

Переменная репозитория `IOS_BUNDLE_ID` (не секрет) задаёт bundle id для
`ExportOptions.plist`.

### Как запустить CI/CD локально

Локально workflow можно проверить двумя способами.

**1. Те же команды, что в CI (без Docker и секретов):**

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
# при желании с Firebase web:
# flutter build web --release --dart-define-from-file=.env
```

**2. Через [`act`](https://github.com/nektos/act)** (нужны Docker Desktop и `act`):

```bash
# CI-workflow (событие pull_request)
act pull_request -W .github/workflows/flutter-ci.yml

# CI-workflow (событие push в main)
act push -W .github/workflows/flutter-ci.yml

# Release-workflow для тега v0.3.0 (без секретов: APK с debug-подписью, iOS job будет пропущен)
act push -W .github/workflows/flutter-release.yml \
  --eventpath <(printf '{"ref":"refs/tags/v0.3.0","ref_name":"v0.3.0","ref_type":"tag"}')

# С секретами подписи:
act push -W .github/workflows/flutter-release.yml \
  --secret-file .secrets \
  --eventpath <(printf '{"ref":"refs/tags/v0.3.0","ref_name":"v0.3.0","ref_type":"tag"}')
```

> На машине, где готовился проект, `act` и Docker отсутствуют, поэтому workflow
> проверены статически (`actionlint` — 0 замечаний) и прогоном эквивалентных команд
> CI локально. GitHub-hosted macOS-раннер с Xcode для iOS-job и реальные секреты
> подписи в локальной среде недоступны.

### Релиз на GitHub

```bash
# убедитесь, что версия в pubspec.yaml обновлена (version: 0.3.0+3)
git tag v0.3.0
git push origin v0.3.0
```

После пуша тега запускается `flutter-release.yml`; по завершении в разделе
**Releases** появится релиз с APK (и IPA, если настроены iOS-секреты).

## Сборка для релиза

### Переменные окружения

Все примеры собраны в [`.env.example`](.env.example); реальные `.env*`,
`key.properties`, `*.jks`, `google-services.json`, `GoogleService-Info.plist`
добавлены в `.gitignore`.

> **Важно:** переменные подписи и Fastlane нельзя передавать во Flutter через
> `--dart-define-from-file` для web/release-сборок — держите их в GitHub Secrets,
> shell-окружении или отдельном `.env.signing`. В `.env` для
> `--dart-define-from-file` должны быть только `FIREBASE_*`.

| Переменная | Где используется | Назначение |
| --- | --- | --- |
| `FIREBASE_ENABLED` | Flutter dart-define | `false` полностью отключает телеметрию |
| `FIREBASE_WEB_API_KEY`, `FIREBASE_WEB_APP_ID`, `FIREBASE_WEB_MESSAGING_SENDER_ID`, `FIREBASE_WEB_PROJECT_ID`, `FIREBASE_WEB_MEASUREMENT_ID` | Flutter web dart-defines | обязательные поля web-конфигурации Firebase |
| `FIREBASE_WEB_AUTH_DOMAIN`, `FIREBASE_WEB_STORAGE_BUCKET` | Flutter web dart-defines | необязательные поля |
| `ANDROID_KEYSTORE_PATH` | локально / Fastlane | путь к keystore (например `android/app/upload-keystore.jks`) |
| `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | Gradle / CI / Fastlane | параметры release-подписи Android |
| `ANDROID_KEYSTORE_BASE64` | GitHub Secrets | keystore в base64 для release workflow |
| `GOOGLE_SERVICES_JSON` | GitHub Secrets | содержимое `google-services.json` для release APK |
| `IOS_TEAM_ID`, `IOS_BUNDLE_ID` | CI / Fastlane / Xcode | команда и bundle id iOS |
| `IOS_CERTIFICATE_P12_BASE64`, `IOS_CERTIFICATE_PASSWORD` | GitHub Secrets | distribution-сертификат iOS |
| `IOS_PROVISIONING_PROFILE_BASE64` | GitHub Secrets | App Store provisioning profile |
| `IOS_MATCH_GIT_URL`, `IOS_MATCH_PASSWORD` | Fastlane `beta_ios` | синхронизация сертификатов через fastlane match |
| `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_API_KEY_BASE64` | Fastlane `beta_ios` | загрузка в TestFlight без Apple ID |
| `FIREBASE_APP_ID_ANDROID`, `FIREBASE_APP_ID_IOS`, `FIREBASE_TOKEN` | Fastlane | Firebase App Distribution |
| `FIREBASE_TESTERS_GROUPS`, `FIREBASE_TESTERS`, `RELEASE_NOTES` | Fastlane `beta_android` | параметры рассылки |

### Android APK вручную

1. Создайте keystore (один раз):

   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Создайте `android/key.properties` (в `.gitignore`):

   ```properties
   storePassword=ваш_пароль_keystore
   keyPassword=ваш_пароль_ключа
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```

   `android/app/build.gradle.kts` читает этот файл и создаёт `signingConfig`
   `release`. Если файла нет, используется debug-подпись (только для локальных
   проверок).

3. При необходимости положите `android/app/google-services.json` (Firebase
   включится автоматически: Gradle применит плагин Google Services только при
   наличии файла).

4. Соберите APK:

   ```bash
   flutter pub get
   flutter build apk --release --build-name=0.3.0 --build-number=3
   # результат: build/app/outputs/flutter-apk/app-release.apk

   # для Google Play удобнее bundle:
   flutter build appbundle --release --build-name=0.3.0 --build-number=3
   ```

### iOS IPA вручную (только macOS + Xcode)

1. Настройте bundle identifier и Team в `ios/Runner.xcworkspace` → Runner →
   Signing & Capabilities (или используйте fastlane match).
2. Добавьте `GoogleService-Info.plist` в target `Runner` (если нужен Firebase).
3. Создайте `ios/ExportOptions.plist` (пример — в
   [`fastlane/README.md`](fastlane/README.md)) со своим Team ID и профилем.
4. Соберите IPA:

   ```bash
   flutter pub get
   flutter build ipa --release \
     --build-name=0.3.0 --build-number=3 \
     --export-options-plist=ios/ExportOptions.plist
   # результат: build/ios/ipa/*.ipa
   ```

Без настроенной подписи можно проверить компиляцию: `flutter build ios --release --no-codesign`
(получится `Runner.app`, не IPA).

### Fastlane

Опциональные lanes описаны в [`fastlane/README.md`](fastlane/README.md):

```bash
bundle install
bundle exec fastlane beta_android   # APK → Firebase App Distribution
bundle exec fastlane beta_ios       # IPA → TestFlight (macOS)
```

## Навигация и обоснование UI-решений

### Выбранный вариант: 3 вкладки нижней навигации

Навигация реализована через **Material 3 `NavigationBar`** — актуальный преемник
`BottomNavigationBar` с тем же назначением. Вкладки: **Журнал**, **Отчёт**,
**Добавить**. Стартовая вкладка — «Журнал». Настройки открываются иконкой
шестерёнки в AppBar отдельным маршрутом и не занимают четвёртую вкладку.

| Критерий | 3 вкладки (выбрано) | Журнал + FAB |
| --- | --- | --- |
| Доступность добавления | Постоянная подписанная вкладка «Добавить» | FAB меньше и не имеет текстовой подписи |
| Доступ к отчёту | Один тап из любой точки | Нужен отдельный вход в AppBar/меню |
| Конфликты с контентом | Нет: навигация отделена от списка и форм | FAB перекрывает нижние карточки и SnackBar |
| Узкие экраны (320 dp) | 3 короткие подписи помещаются | FAB занимает угол списка |
| Сохранение состояния | `IndexedStack` хранит черновик формы и скролл | Черновик теряется при переходах |
| После сохранения | Автопереход на «Журнал» + SnackBar | Возврат `Navigator.pop` + SnackBar |

Почему так:

- Все три действия — равноправные верхнеуровневые разделы, поэтому каждая цель
  видна и доступна в один тап. Для эмоционального дневника частый сценарий —
  «открыть → добавить → увидеть запись» — не требует искать FAB или меню.
- `IndexedStack` сохраняет состояние вкладок: недозаполненная форма не пропадает
  при переключении на журнал, а список сохраняет позицию скролла.
- После успешного сохранения `HomeScreen` инвалидирует `entriesProvider` и
  `weeklyStatsProvider`, переключает вкладку на «Журнал» и показывает SnackBar
  «Запись добавлена». Форма при этом сбрасывается.
- Пустые состояния журнала и отчёта содержат кнопку «Добавить», которая переводит
  на вкладку добавления.

### Удаление: иконка + диалог, а не swipe

В карточке записи используется иконка корзины с подтверждающим `AlertDialog`.
Swipe-to-delete отклонён: случайное движение пальцем удаляет данные без
возможности отмены, жест плохо обнаруживается на web/desktop и менее доступен
для скринридеров. Иконка с tooltip «Удалить запись» и явным диалогом безопаснее и
предсказуемее для MVP.

### Тема и визуальный язык

- **Material 3**, seed-цвет `#6750A4` (спокойный фиолетовый), автоматическое
  переключение светлой/тёмной темы по системе (`ThemeMode.system`).
- Карточки с радиусом 20 и тонкой обводкой, `ElevatedButton` с радиусом 16 и
  высотой 52, кастомный `SliderThemeData` (толстая дорожка, value indicator),
  заполненный `InputDecoration`.
- **Emoji вместо шрифта иконок**: 😊 😢 😠 😰 😌 🤩 😴 😐 рендерятся обычным
  `Text` с явным `fontSize` (без подключения дополнительных шрифтов). У каждой
  эмоции свой акцентный цвет для аватара, выделения плитки и столбца диаграммы.
- **Доступность**: текстовые подписи эмоций, `Semantics(selected/button)` на
  плитках, tooltip’ы на иконках и вкладках, семантическая метка у диаграммы,
  дублирование чисел диаграммы текстовым списком счётчиков.

### Адаптивность (320–600 dp)

- Контент всех вкладок и настроек ограничен `maxWidth: 600` и центрируется; на
  узких экранах занимает всю ширину с отступами 16 dp.
- Сетка эмоций всегда 2 колонки (2×4), фиксированная высота плитки 74 dp; длинные
  названия («Воодушевлённый») переносятся максимум на 2 строки, не ломая сетку.
- Формы и отчёт прокручиваются (`SingleChildScrollView`), журнал — `ListView`.
  При открытой клавиатуре форма остаётся доступной для скролла.
- Числа, подписи и строки сводки переносятся (`Expanded`, `Wrap`), а не
  обрезаются. Диаграмма занимает всю ширину карточки; ширина столбцов
  вычисляется из доступного места (10–22 dp).
- Проверено widget-тестами на размерах **320×640** и **600×900** без overflow,
  включая экран настроек на 320 dp.

### Обработка ошибок и пустых состояний

| Ситуация | Что видит пользователь |
| --- | --- |
| `entriesProvider` в `AsyncError` | `ErrorView`: иконка, «Не удалось загрузить записи.» и кнопка «Повторить» (`ref.invalidate(entriesProvider)`) |
| `weeklyStatsProvider` в `AsyncError` | `ErrorView`: «Не удалось загрузить отчёт за неделю.» и кнопка «Повторить» |
| Журнал пуст | `EmptyState`: иконка, «Нет записей. Добавьте первую эмоцию!», кнопка «Добавить» |
| В неделе нет записей (`totalEntries == 0`) | `EmptyState`: «Нет данных за эту неделю», кнопка «Добавить» |
| Ошибка `addEntry` | SnackBar «Не удалось сохранить запись. Попробуйте ещё раз.»; форма и выбранная эмоция сохраняются; ошибка уходит в `CrashReporter` как нефатальная |
| Ошибка `deleteEntry` | SnackBar «Не удалось удалить запись. Попробуйте ещё раз.»; список не теряет запись; ошибка уходит в `CrashReporter` |
| Эмоция не выбрана | Кнопка «Сохранить» disabled; повторное нажатие во время сохранения заблокировано флагом `_isSaving` |
| Firebase не настроен | Приложение работает с no-op телеметрией; в настройках статусы «Не настроено»; кнопка тестовой ошибки безопасно сообщает об этом |

## Архитектура

Feature-based Clean Architecture + repository pattern. Зависимости направлены
внутрь: UI и data знают о домене, домен не знает ни о Flutter, ни о drift, ни о
Riverpod.

```text
┌──────────────────────────── app / composition root ──────────────────────────┐
│ main.dart: FirebaseBootstrap.initialize() → ProviderScope(overrides:         │
│   repositoryProvider, analyticsServiceProvider, crashReporterProvider)        │
│ EmotionalDiaryApp: MaterialApp, ThemeMode.system, AppLocalizations           │
│ AppTheme: Material 3 light / dark                                             │
│ firebase_options.dart: env-driven web options / native config files          │
└─────────────────────────────────────┬─────────────────────────────────────────┘
                                      │
┌──────────────── presentation ────────▼────────────────────────────────────────┐
│ screens/: HomeScreen, JournalScreen, AddMoodScreen, WeeklyReportScreen       │
│ widgets/: MoodEntryCard, WeeklyBarChart, EmotionAvatar, EmptyState, ErrorView│
│ providers/: appDatabaseProvider, repositoryProvider, entriesProvider, ...    │
│ l10n/: EmotionLocalization.label; theme/: EmotionVisuals (emoji, colors)      │
│ settings feature: SettingsScreen (telemetry status + test error)             │
└─────────────────────────────────────┬─────────────────────────────────────────┘
                                      │ зависит от абстракций MoodRepository,
                                      │ AnalyticsService, CrashReporter
┌──────────────── domain ─────────────▼────────────────────────────────────────┐
│ Emotion, MoodEntry, WeeklyStats, MoodRepository — чистый Dart (только meta)  │
└─────────────────────────────────────▲─────────────────────────────────────────┘
                                      │ реализует
┌──────────────── data + core/database ┴───────────────────────────────────────┐
│ DriftMoodRepository → AppDatabase (drift) → SQLite (native / web WASM)       │
│ core/analytics: AnalyticsService → FirebaseAnalyticsService | NoOp           │
│ core/crash_reporting: CrashReporter → FirebaseCrashReporter | NoOp           │
│ core/firebase: FirebaseBootstrap (условная инициализация, error handlers)    │
└───────────────────────────────────────────────────────────────────────────────┘
```

- **domain** — сущности, инварианты и контракт репозитория. Никаких импортов
  Flutter/drift/Riverpod/telemetry.
- **data** — реализация репозитория и маппинг строк drift в доменные объекты.
- **presentation** — экраны, виджеты, Riverpod-провайдеры и локализация ярлыков.
  UI не обращается к drift или Firebase напрямую: только к абстракциям через
  провайдеры.
- **app** — точка сборки: тема, `MaterialApp`, `ProviderScope` overrides.
- **core** — БД (`AppDatabase`), аналитика, crash reporting и Firebase bootstrap.
- В `main.dart` явно переопределены `repositoryProvider`, `analyticsServiceProvider`
  и `crashReporterProvider`.

### Структура проекта

```text
.
├── .env.example                       # примеры переменных (Firebase / подпись / Fastlane)
├── .github/workflows/
│   ├── flutter-ci.yml                 # push main / PR → analyze, test, build web, artifact
│   └── flutter-release.yml            # тег v* → APK/IPA → GitHub Release
├── Gemfile                            # fastlane + firebase_app_distribution
├── fastlane/
│   ├── Fastfile                       # lanes beta_android, beta_ios
│   └── README.md                      # инструкция по Fastlane
├── analysis_options.yaml
├── build.yaml                         # drift_dev: ISO-8601 даты, fatal_warnings
├── l10n.yaml                          # генерация AppLocalizations
├── pubspec.yaml
├── android/ · ios/ · web/             # платформенные проекты Flutter
│   ├── android/settings.gradle.kts    # google-services plugin 4.6.0 (apply false)
│   ├── android/app/build.gradle.kts   # условный Google Services + release signing
│   └── web/drift_worker.js, sqlite3.wasm
├── docs/
│   ├── firebase-setup.md              # пошаговая настройка Firebase
│   └── screenshots/                   # скриншоты из README
├── lib/
│   ├── main.dart                      # bootstrap Firebase + ProviderScope + runApp
│   ├── firebase_options.dart          # шаблон / совместимость с flutterfire configure
│   ├── emotional_diary.dart           # публичный barrel
│   ├── app/
│   │   ├── emotional_diary_app.dart   # MaterialApp, темы, локализация
│   │   └── theme.dart                 # Material 3 light / dark
│   ├── core/
│   │   ├── analytics/analytics_service.dart
│   │   ├── crash_reporting/crash_reporter.dart
│   │   ├── firebase/firebase_bootstrap.dart
│   │   └── database/
│   │       ├── app_database.dart
│   │       ├── app_database.g.dart
│   │       └── tables/mood_entries_table.dart
│   ├── features/
│   │   ├── mood/
│   │   │   ├── domain/entities/{emotion,mood_entry,weekly_stats}.dart
│   │   │   ├── domain/repositories/mood_repository.dart
│   │   │   ├── data/mappers/mood_entry_mapper.dart
│   │   │   ├── data/repositories/drift_mood_repository.dart
│   │   │   └── presentation/
│   │   │       ├── l10n/emotion_localization.dart
│   │   │       ├── providers/mood_providers.dart
│   │   │       ├── screens/{home,journal,add_mood,weekly_report}_screen.dart
│   │   │       ├── theme/emotion_visuals.dart
│   │   │       ├── utils/date_time_formatting.dart
│   │   │       └── widgets/{emotion_avatar,empty_state,error_view,mood_entry_card,weekly_bar_chart}.dart
│   │   └── settings/presentation/screens/settings_screen.dart
│   └── l10n/
│       ├── arb/{app_en,app_ru,app_uk}.arb
│       └── generated/                 # AppLocalizations (flutter gen-l10n)
└── test/
    ├── emotional_diary_test.dart
    ├── helpers/{in_memory_mood_repository,mood_repository_contract,recording_telemetry}.dart
    ├── core/analytics/analytics_service_test.dart
    ├── core/crash_reporting/crash_reporter_test.dart
    ├── core/firebase/firebase_bootstrap_test.dart
    ├── features/mood/domain/{emotion,mood_entry,weekly_stats}_test.dart
    ├── features/mood/data/repositories/{drift,in_memory}_mood_repository_test.dart
    ├── features/mood/presentation/providers/mood_providers_test.dart
    ├── features/mood/presentation/screens/{home_screen,analytics_integration}_test.dart
    ├── features/settings/presentation/screens/settings_screen_test.dart
    └── l10n/app_localizations_test.dart
```

Сгенерированные файлы (`app_database.g.dart`, `lib/l10n/generated/*`) лежат в
репозитории, чтобы проект можно было сразу открыть и проанализировать. После
изменения таблиц/ARB их нужно перегенерировать (см. [Запуск и проверка](#запуск-и-проверка)).

## Почему Riverpod

- **Явное внедрение зависимостей без `BuildContext`.** В `main.dart` через
  `ProviderScope` переопределяются `repositoryProvider` (на
  `DriftMoodRepository`), `analyticsServiceProvider` и `crashReporterProvider`.
  `appDatabaseProvider` владеет `AppDatabase` и закрывает его в `ref.onDispose`.
  UI и тесты получают зависимости через `ref`, а не через глобальные синглтоны.
- **Простая подмена в тестах.** Widget-тесты переопределяют репозиторий на
  `InMemoryMoodRepository`, аналитику и crash reporter — на записывающие fakes;
  unit-тесты сервисов используют mocktail-моки `FirebaseAnalytics` и
  `FirebaseCrashlytics`. Реальный Firebase в тестах не инициализируется.
- **Реактивные асинхронные данные.** `entriesProvider` и `weeklyStatsProvider` —
  `FutureProvider`; экраны — `ConsumerWidget` с `ref.watch(...)`, поэтому UI
  автоматически показывает loading / data / error. После мутаций
  `ref.invalidate(...)` перезагружает оба провайдера.
- **Разделение состояния.** Персистентные асинхронные данные живут в Riverpod;
  локальное состояние формы (выбранная эмоция, значение слайдера, текст заметки,
  флаг сохранения) — в `ConsumerState<AddMoodScreen>`. Настройки — обычный
  `ConsumerWidget`, читающий статусы сервисов из провайдеров.
- **Почему не альтернативы.** `setState`/`InheritedWidget` не дают удобного DI и
  кэширования асинхронных зависимостей; `BLoC` требует больше шаблонного кода
  (event/state-классы) для MVP; `GetX` смешивает DI, навигацию и состояние и хуже
  изолируется в тестах. Riverpod даёт компиляционную безопасность, тестируемость
  и масштабируемость без лишней церемонии.

### Провайдеры

| Провайдер | Тип | Назначение |
| --- | --- | --- |
| `appDatabaseProvider` | `Provider<AppDatabase>` | создаёт `AppDatabase()` (native-файл или web WASM) и закрывает при dispose |
| `repositoryProvider` | `Provider<MoodRepository>` | в `main.dart` переопределён на `DriftMoodRepository`; в тестах — fake или drift in-memory |
| `entriesProvider` | `FutureProvider<List<MoodEntry>>` | все записи через `repository.getEntries()`, новые сначала |
| `weeklyStatsProvider` | `FutureProvider<WeeklyStats>` | статистика текущей календарной недели |
| `analyticsServiceProvider` | `Provider<AnalyticsService>` | no-op по умолчанию; в `main.dart` — `FirebaseAnalyticsService` при активном Firebase; в тестах — записывающий fake |
| `crashReporterProvider` | `Provider<CrashReporter>` | no-op по умолчанию; в `main.dart` — `FirebaseCrashReporter` (кроме web и сборок без Firebase) |

Мутации, инвалидация и телеметрия:

```dart
// AddMoodScreen: сохранение через репозиторий
await repository.addEntry(
  MoodEntry(
    emotion: emotion,
    intensity: intensity,
    note: _noteController.text.trim(),
    timestamp: DateTime.now(),
  ),
);
unawaited(analytics.logMoodAdded(emotion: emotion, intensity: intensity));

// HomeScreen после onSaved:
ref.invalidate(entriesProvider);
ref.invalidate(weeklyStatsProvider);
// + переход на вкладку «Журнал» и SnackBar «Запись добавлена»
```

**Пример использования ядра вне UI:**

```dart
final repository = DriftMoodRepository(database); // или InMemoryMoodRepository в тестах

final saved = await repository.addEntry(
  MoodEntry(
    emotion: Emotion.happy,
    intensity: 8,
    note: 'Солнечное утро',
    timestamp: DateTime(2026, 3, 10, 9, 30),
  ),
);

final entries = await repository.getEntries(
  from: DateTime(2026, 3, 9),
  to: DateTime(2026, 3, 15, 23, 59, 59),
);

final stats = await repository.getWeeklyStats(
  referenceDate: DateTime(2026, 3, 11),
);
// stats.totalEntries == 1, stats.dominantEmotion == Emotion.happy

final deleted = await repository.deleteEntry(saved.id!);
```

## Модель данных и правила

### `Emotion`

```dart
enum Emotion { happy, sad, angry, anxious, calm, excited, tired, neutral }
```

Порядок объявления зафиксирован тестом и используется как детерминированный
tie-breaker для `WeeklyStats.dominantEmotion`. В БД эмоция хранится **по имени**
(`textEnum<Emotion>()`), а не по индексу: добавление новых значений в конец enum
безопаснее. Переименование значений потребует миграции данных.

### `MoodEntry`

| Поле | Тип | Правила |
| --- | --- | --- |
| `id` | `int?` | `null` до сохранения; id назначает репозиторий (`AUTOINCREMENT`) |
| `emotion` | `Emotion` | одно из 8 значений |
| `intensity` | `int` | от 1 до 10 включительно; иначе `RangeError` |
| `note` | `String` | свободный текст, по умолчанию `''`; в UI `maxLength: 200`, `trim()` при сохранении |
| `timestamp` | `DateTime` | момент переживания; принимается local или UTC, флаг времени сохраняется в БД |

Модель неизменяемая (`@immutable`), поддерживает `copyWith`, сравнение по значению
(`==` / `hashCode`) и содержит `MoodEntry.minIntensity` / `MoodEntry.maxIntensity`.

### Таблица `mood_entries` (схема v1)

| Колонка | SQL-тип | Ограничения |
| --- | --- | --- |
| `id` | `INTEGER` | `NOT NULL PRIMARY KEY AUTOINCREMENT` |
| `emotion` | `TEXT` | `NOT NULL`, имя значения `Emotion` |
| `intensity` | `INTEGER` | `NOT NULL`, `CHECK("intensity" >= 1 AND "intensity" <= 10)` |
| `note` | `TEXT` | `NOT NULL DEFAULT ''` |
| `timestamp` | `TEXT` | `NOT NULL`, ISO-8601 (см. ниже) |

Дополнительно создаётся индекс `idx_mood_entries_timestamp` по `timestamp`.

**Миграция v1.** `AppDatabase.schemaVersion == 1`. В `MigrationStrategy.onCreate`
выполняется `migrator.createAll()` (таблица + индекс). `onUpgrade` пока пуст: это
первая версия схемы. Для будущих версий нужно увеличивать `schemaVersion` и
добавлять явные последовательные шаги миграции.

**Хранение времени.** В `build.yaml` включено
`store_date_time_values_as_text: true`. Даты пишутся как ISO-8601 в `TEXT`,
сохраняют микросекунды и флаг UTC/local (UTC — с суффиксом `Z`, локальное время —
со смещением). Фильтрация по `from` / `to` и недельным границам выполняется в SQL
через drift, который сравнивает моменты времени, а не строки. Итоговая сортировка
в `getEntries` делается в Dart по `DateTime.compareTo`, потому что при смешивании
local- и UTC-записей лексикографический `ORDER BY` по тексту дал бы неверный
порядок; при равных моментах порядок решается по `id` (новее — выше).

**Web-хранилище.** На web `AppDatabase` передаёт в `driftDatabase` опции
`DriftWebOptions(sqlite3Wasm: 'sqlite3.wasm', driftWorker: 'drift_worker.js')`.
Оба файла лежат в `web/` и собраны из drift 2.36.0. Без COOP/COEP заголовков drift
использует `sharedIndexedDb` (проверено в Chrome); при необходимости OPFS можно
включить заголовками `--web-header=Cross-Origin-Opener-Policy=same-origin` и
`--web-header=Cross-Origin-Embedder-Policy=require-corp`.

### `MoodRepository`

```dart
abstract interface class MoodRepository {
  Future<MoodEntry> addEntry(MoodEntry entry);
  Future<List<MoodEntry>> getEntries({DateTime? from, DateTime? to});
  Future<bool> deleteEntry(int id);
  Future<WeeklyStats> getWeeklyStats({DateTime? referenceDate});
}
```

Контракт (проверяется общими contract-тестами для in-memory fake и для drift):

- `addEntry(entry)` всегда вставляет **новую** строку и возвращает сохранённую
  запись с назначенным `id`. Если у входного объекта уже был `id`, он игнорируется.
- `getEntries({from, to})` возвращает записи **от новых к старым**. `from` и `to`
  включительны, сравниваются моменты времени (UTC и local эквивалентны).
  Любую границу можно не указывать. Если `from > to`, результат пуст.
- `deleteEntry(id)` возвращает `true`, только если запись существовала и была
  удалена; повторное удаление или неизвестный `id` — `false`.
- `getWeeklyStats()` без аргументов считает статистику **текущей** календарной
  недели; необязательный `referenceDate` нужен для тестируемости.

### `WeeklyStats` и правило недели

- Неделя — **календарная, с понедельника 00:00 до следующего понедельника 00:00**
  в локальном часовом поясе. `weekStart` включителен, `weekEnd` исключителен.
  Границы считаются календарной арифметикой (`DateTime(year, month, day ± n)`), а
  не прибавлением `Duration(days: 7)`, поэтому переход на летнее время не сдвигает
  полночь. `referenceDate` в UTC сначала приводится к локальному времени.
- `countByEmotion` — неизменяемая `Map<Emotion, int>`; всегда содержит все 8 эмоций
  (нули для отсутствующих).
- `totalEntries` — сумма всех счётчиков.
- `averageIntensity` — среднее арифметическое интенсивностей; `0` для пустой недели.
- `dominantEmotion` — эмоция с максимальным числом записей или `null` для пустой
  недели. При равенстве побеждает эмоция, объявленная в `Emotion` раньше.
- Конструктор проверяет `weekStart < weekEnd`, неотрицательные счётчики и среднее
  в диапазоне `0..10` (включая `NaN`).

**Как это отображается в отчёте:** заголовок «Отчёт за неделю (ПН — ВС)» и период
(например, «21 дек. – 27 дек. 2026 г.»); `BarChart` с 8 столбцами (высота =
количество, ось X — emoji эмоций, touch-tooltip с названием и числом); карточка
сводки со средней интенсивностью (`toStringAsFixed(1)`, например `6.3`),
доминирующей эмоцией (`Счастливый 🎉`) и общим числом записей; карточка счётчиков
только для эмоций с `count > 0` в виде «Счастливый: 2».

## Локализация

- Поддерживаемые локали: **English (`en`), Русский (`ru`), Українська (`uk`)**.
- Исходные строки: `lib/l10n/arb/app_en.arb` (шаблон), `app_ru.arb`, `app_uk.arb`.
- Настройки: `l10n.yaml` (`arb-dir: lib/l10n/arb`,
  `output-dir: lib/l10n/generated`, класс `AppLocalizations`).
- Генерация: `flutter pub get` (при `flutter: generate: true`) либо вручную
  `flutter gen-l10n`. Результат — `lib/l10n/generated/app_localizations*.dart`.
- **Все строки интерфейса** берутся из `AppLocalizations.of(context)`: заголовки,
  вкладки, подсказки, кнопки, пустые состояния, ошибки, диалоги, tooltip’ы,
  семантические метки и SnackBar’ы. В коде UI нет захардкоженных фраз.
- Названия эмоций: `EmotionLocalization.label(AppLocalizations)` в
  `lib/features/mood/presentation/l10n/emotion_localization.dart`. Доменный enum
  остаётся свободным от Flutter и сгенерированного кода.
- Даты и период недели форматируются `intl` (`DateFormat`) с использованием
  `AppLocalizations.localeName`, поэтому меняются вместе с языком.
- Язык следует за локалью устройства (`MaterialApp.locale` не задан). Если язык
  устройства не поддерживается, используется первый поддерживаемый — английский.
  Для тестов и превью `EmotionalDiaryApp(locale: Locale('ru'))` позволяет явно
  зафиксировать локаль.

Ключи этапа 2: `journalTab`, `reportTab`, `addTab`, `addEntryTitle`,
`addEntryPrompt`, `intensityLabel`, `noteLabel`, `noteHint`, `saveButton`,
`entrySavedMessage`, `emptyJournalTitle`, `addButton`, `deleteEntryTooltip`,
`deleteDialogTitle`, `deleteDialogMessage`, `cancelButton`, `deleteButton`,
`entryDeletedMessage`, `saveEntryError`, `deleteEntryError`, `entriesLoadError`,
`reportLoadError`, `retryButton`, `emptyReportTitle`, `weeklyStatsTitle`,
`summaryTitle`, `chartTitle`, `chartSemanticsLabel`, `countsTitle`,
`totalEntriesLabel`, `averageIntensityLabel`, `dominantEmotionLabel`.

Ключи этапа 3 (экран настроек): `settingsTooltip`, `settingsTitle`,
`telemetryTitle`, `telemetryDescription`, `analyticsStatusLabel`,
`crashlyticsStatusLabel`, `statusConnected`, `statusNotConfigured`,
`testErrorButton`, `testErrorDialogTitle`, `testErrorDialogMessage`,
`testErrorSentMessage`, `testErrorNotConfiguredMessage`.

Чтобы добавить строку: добавьте ключ в `app_en.arb` и переводы в `app_ru.arb` /
`app_uk.arb`, затем выполните `flutter gen-l10n`.

## Запуск и проверка

### Требования

- Flutter 3.x с Dart **>= 3.13** (проверено на Flutter 3.50.3 / Dart 3.14.3).
  Версия зафиксирована в `pubspec.yaml`: `environment: sdk: ^3.13.0`.
  `material_ui ^1.14.0` требует Flutter >= 3.47; Firebase-пакеты требуют
  Flutter >= 3.44.
- Доступ к pub.dev для первой загрузки зависимостей (`flutter pub get`).
- Для `flutter run` нужно хотя бы одно доступное устройство/платформа:
  - **Web**: Chrome/Edge (проверено);
  - **Android**: Android SDK + эмулятор или устройство;
  - **iOS**: macOS + Xcode + симулятор/устройство.
- Для тестов SQLite не требует отдельной СУБД: используется
  `NativeDatabase.memory()`.
- Firebase и секреты **не обязательны** для запуска, тестов и web-сборки.

### Команды

Выполняются из корня проекта:

```bash
# 1. Зависимости (также генерирует AppLocalizations благодаря flutter.generate: true)
flutter pub get

# 2. Генерация кода drift (AppDatabase, MoodEntryRow, MoodEntriesCompanion)
dart run build_runner build

# 3. Проверка статического анализа — должно быть 0 ошибок/предупреждений
flutter analyze

# 4. Все тесты — должны быть зелёными (132 теста)
flutter test

# 5. Запуск приложения
flutter run -d chrome                              # web без Firebase
flutter run -d chrome --dart-define-from-file=.env # web с Firebase (см. docs/firebase-setup.md)
flutter run -d <device-id>                         # Android/iOS; Firebase — при наличии config-файлов
```

Ожидаемый результат проверки:

```text
$ flutter analyze
No issues found!

$ flutter test
All tests passed!   # 132 теста
```

Полезные команды при разработке:

```bash
# Перегенерировать локализацию после правки ARB
flutter gen-l10n

# Запустить только тесты аналитики / настроек
flutter test test/core test/features/settings

# Наблюдать за изменениями для drift
dart run build_runner watch

# Release-сборка web (без Firebase и с Firebase)
flutter build web --release
flutter build web --release --dart-define-from-file=.env

# Форматирование
dart format lib test
```

Если `dart run build_runner build` сообщает о конфликтующих файлах (в старых
версиях build_runner), выполните
`dart run build_runner build --delete-conflicting-outputs`. В build_runner 2.17+,
используемом здесь, этот флаг удалён и не нужен.

### Что именно проверено в этой среде

- `flutter pub get` — успешно, `AppLocalizations` сгенерированы.
- `dart run build_runner build` — успешно.
- `flutter analyze` — `No issues found!`.
- `flutter test` — **132 теста, все зелёные** (104 теста этапов 1–2 + 28 новых
  тестов этапа 3).
- `flutter build web --release` — `Built build\web` (без Firebase-переменных, с
  no-op телеметрией).
- Release-сборка загружена в Chrome (headless, `ru-RU`, 390×844): приложение
  стартует без ошибок в консоли, работает без Firebase-конфигурации; экран
  настроек показывает «Не настроено» для Analytics и Crashlytics; скриншоты в
  `docs/screenshots/` обновлены из этой сборки.
- `.github/workflows/*.yml` проверены `actionlint 1.7.12` — 0 замечаний; команды
  CI (`pub get`, `analyze`, `test`, `build web --release`) выполнены локально.
- **Не проверено вживую в этой среде:** отправка событий в Firebase DebugView и
  появление ошибок в Crashlytics-консоли (нет реального Firebase-проекта и
  Android/iOS-устройства), запуск `act` (нет Docker), сборка APK/IPA и Fastlane
  (нет Android SDK, Xcode, Ruby и секретов подписи). Эти части покрыты
  unit/widget-тестами с моками и статической проверкой workflow; инструкции по
  проверке — в `docs/firebase-setup.md`.

## Тесты

`flutter test` запускает **132 теста**: 94 теста ядра (этап 1), 10 widget-тестов
UI (этап 2) и 28 новых тестов этапа 3.

### Этап 3 — аналитика, crash reporting, Firebase bootstrap, настройки (28 тестов)

- **`test/core/analytics/analytics_service_test.dart` (9 тестов)** — mocktail-мок
  `FirebaseAnalytics`: `mood_added` с `emotion` (имя значения enum) и `intensity`
  (целое), все 8 эмоций, `mood_deleted`, `weekly_report_viewed`, `app_opened` без
  параметров, `isEnabled`, проброс ошибки `logEvent`, no-op реализация, константы
  имён событий.
- **`test/core/crash_reporting/crash_reporter_test.dart` (4 теста)** — mock
  `FirebaseCrashlytics`: `FirebaseCrashReporter` вызывает
  `FirebaseCrashlytics.recordError` с `reason` и `fatal: false/true`; no-op
  реализация; `configureGlobalErrorHandlers` сохраняет прежний
  `FlutterError.onError`, передаёт framework-ошибки как нефатальные, а
  `PlatformDispatcher.onError` — как фатальные с возвратом `true`.
- **`test/core/firebase/firebase_bootstrap_test.dart` (7 тестов)** — правила
  условной инициализации: `FIREBASE_ENABLED=false`, web требует полный набор
  `FIREBASE_WEB_*` включая `measurementId`, native mobile пытается
  инициализироваться даже с пустым шаблоном (читает config-файлы), неизвестные
  платформы пропускаются, проверка `hasUsableOptions`, состав
  `TelemetryServices.disabled`.
- **`test/features/mood/presentation/screens/analytics_integration_test.dart`
  (4 теста)** — полное приложение с записывающими fakes: `app_opened` один раз при
  старте; `weekly_report_viewed` только при переходе на вкладку отчёта;
  `mood_added` с эмоцией и интенсивностью после сохранения; `mood_deleted` только
  после подтверждённого удаления; при ошибке сохранения `mood_added` не летит, а
  `CrashReporter` получает нефатальную ошибку с причиной `add_mood_failed`.
- **`test/features/settings/presentation/screens/settings_screen_test.dart`
  (4 теста)** — статусы «Подключено» / «Не настроено», отмена и подтверждение
  диалога «Вызвать ошибку», вызов `CrashReporter.recordError(...,
  reason: 'settings_test_error', fatal: false)`, безопасный fallback без
  Firebase, локализация EN/RU/UK и отсутствие overflow на 320 dp.

### Этап 2 — UI (10 widget-тестов)

`test/features/mood/presentation/screens/home_screen_test.dart` поднимает всё
приложение `EmotionalDiaryApp` с `InMemoryMoodRepository` (телеметрия по
умолчанию — no-op) и проверяет:

1. Стартовый экран — журнал: `NavigationBar`, пустое состояние, кнопка
   «Добавить», `RefreshIndicator`.
2. Пустой отчёт: «Нет данных за эту неделю», отсутствие `BarChart`, переход на
   вкладку добавления по кнопке.
3. Полный сценарий добавления: Save disabled до выбора эмоции → выбор эмоции →
   слайдер на 8 → заметка → сохранение → возврат в журнал, SnackBar «Запись
   добавлена», карточка с эмоцией, `8/10` и заметкой, запись в репозитории,
   сброс формы.
4. Ограничение заметки `maxLength: 200` (ввод 250 символов обрезается до 200).
5. Журнал: порядок от новых к старым, emoji, локализованные дата/время, эмоция,
   интенсивность и заметка.
6. Удаление: отмена в диалоге сохраняет запись; подтверждение удаляет её,
   показывает SnackBar «Запись удалена» и возвращает пустое состояние.
7. Недельный отчёт: заголовок, `BarChart` ровно с 8 столбцами и высотами
   `[2, 0, 0, 0, 1, 0, 0, 0]`, счётчики только для `count > 0` («Счастливый: 2»,
   «Спокойный: 1», отсутствие нулевых), «Средняя интенсивность: 6.3»,
   «Преобладающая эмоция: Счастливый 🎉», «Всего записей: 3».
8. Локализация по локали устройства (`platformDispatcher.localesTestValue`):
   `en`, `ru`, `uk` — вкладки, пустое состояние, подсказка и кнопка сохранения;
   неподдерживаемая локаль (`de`) откатывается на английский.
9. Ошибки: `entriesProvider` и `weeklyStatsProvider` в состоянии ошибки
   показывают локализованные заглушки с кнопкой «Повторить»; ошибка сохранения
   показывает SnackBar и оставляет пользователя на форме.
10. Адаптивность: журнал, отчёт и форма добавления рендерятся без overflow на
    320×640 и 600×900.

### Этап 1 — ядро (94 теста)

- **Домен**
  - `emotion_test.dart` — ровно 8 значений в стабильном порядке и с ожидаемыми
    именами.
  - `mood_entry_test.dart` — поля, значения по умолчанию, границы 1 и 10,
    `RangeError` для 0 / 11 / отрицательных, точность `timestamp` и флаг UTC,
    Unicode/многострочные заметки, `copyWith`, равенство и `hashCode`, `toString`.
  - `weekly_stats_test.dart` — границы недели (пн–пн, переход года, UTC
    `referenceDate`), пустая неделя, фильтрация `[weekStart, weekEnd)`,
    UTC-записи, среднее, tie-breaker, неизменяемость карты, валидация, равенство.
- **Репозиторий**
  - `test/helpers/mood_repository_contract.dart` — общий контракт: `addEntry`,
    `getEntries` (сортировка, включительные границы, пустой/перевёрнутый
    диапазон, UTC/local как моменты), `deleteEntry`, `getWeeklyStats`.
  - `in_memory_mood_repository_test.dart` — контракт на `InMemoryMoodRepository`.
  - `drift_mood_repository_test.dart` — тот же контракт на реальном drift с
    `NativeDatabase.memory()`, проверки схемы v1 (`user_version`, DDL таблицы и
    индекса), повторное открытие файловой БД, CHECK-ограничение `intensity`,
    хранение 8 эмоций по имени, round-trip timestamp с микросекундами.
- **Riverpod**
  - `mood_providers_test.dart` — `repositoryProvider` создаёт
    `DriftMoodRepository`; `entriesProvider` грузит записи и перезагружается
    после инвалидации; `weeklyStatsProvider`; end-to-end с drift in-memory;
    override репозитория.
- **Локализация**
  - `app_localizations_test.dart` — локали, перевод заголовка, точные названия
    эмоций в `en`/`ru`/`uk`, уникальность ярлыков.
- **Публичный API**
  - `emotional_diary_test.dart` — импорт через `package:emotional_diary/emotional_diary.dart`.

## Ограничения и следующие шаги

Что остаётся за рамками MVP:

- бэкенд, синхронизация между устройствами, авторизация;
- редактирование существующей записи (есть добавление, просмотр, удаление);
- кастомные иконки приложения и шрифты (используются стандартные иконки
  Flutter-шаблона и системные emoji);
- экспорт/импорт данных, напоминания, фильтры по датам;
- Crashlytics на web (плагин FlutterFire не поддерживает web; Analytics работает);
- автоматическая загрузка символов Android при `--split-debug-info`/`--obfuscate`
  (нужна команда `firebase crashlytics:symbols:upload`, см. официальную
  документацию Firebase);
- реальная проверка DebugView/Crashlytics-консоли, сборка APK/IPA и запуск
  Fastlane в этой среде (нет Firebase-проекта, Android SDK, Xcode, Ruby и секретов).

Возможные следующие шаги:

1. **Продукт**: редактирование записи, фильтры по датам, напоминания, экспорт.
2. **Состояние мутаций**: вынести добавление/удаление в `AsyncNotifier`, чтобы
   инвалидация, телеметрия и SnackBar были инкапсулированы в одном месте.
3. **Подпись и дистрибуция**: настроить секреты `flutter-release.yml`, Fastlane
   `beta_android` / `beta_ios`, добавить Crashlytics Gradle-плагин и загрузку
   символов при обфускации.
4. **Качество**: golden-тесты, интеграционные тесты на устройствах, включение
   Firebase-событий в staging-проекте и алерты в Crashlytics.
