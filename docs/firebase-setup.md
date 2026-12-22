# Настройка Firebase Analytics и Crashlytics

Пошаговая инструкция по подключению Firebase к «Эмоциональному дневнику».
Приложение работает и **без** Firebase: если конфигурации нет, `FirebaseBootstrap`
возвращает no-op реализации, а в настройках приложения отображается статус
«Не настроено».

## Как устроена инициализация

| Платформа | Когда Firebase инициализируется | Что используется |
| --- | --- | --- |
| Android | `google-services.json` присутствует в `android/app/` | `Firebase.initializeApp()` без Dart-опций; плагин Google Services применяется Gradle условно |
| iOS | `GoogleService-Info.plist` добавлен в target `Runner` | `Firebase.initializeApp()` без Dart-опций (или сгенерированные `firebase_options.dart`) |
| Web | Заданы все `FIREBASE_WEB_*` dart-defines (`.env` / `--dart-define-from-file`) | `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` |
| Тесты / CI без конфигурации | Firebase не инициализируется | `NoOpAnalyticsService`, `NoOpCrashReporter` |

- Точка входа — `lib/main.dart`: `FirebaseBootstrap.initialize()` вызывается **до**
  `runApp` и не выбрасывает исключений наружу.
- `FIREBASE_ENABLED=false` полностью отключает телеметрию даже при наличии
  конфигурации.
- На web **Crashlytics не поддерживается FlutterFire** и пропускается; Analytics
  работает. В настройках приложения Crashlytics на web будет «Не настроено».
- Ключи и пароли не хранятся в коде: web-конфигурация приходит из dart-defines,
  нативные файлы и `.env` добавлены в `.gitignore`.

## 1. Создание проекта Firebase

1. Откройте [Firebase Console](https://console.firebase.google.com/) и создайте
   проект (или выберите существующий).
2. В разделе **Project settings → General → Your apps** зарегистрируйте
   приложения:
   - **Android**: package name `com.example.emotional_diary` (замените на свой,
     если меняли `applicationId` в `android/app/build.gradle.kts`);
   - **iOS**: bundle ID `com.example.emotionalDiary` (замените на свой из Xcode);
   - **Web**: nickname на ваш выбор.
3. В **Project settings → Integrations** убедитесь, что Google Analytics
   включён — он нужен для Analytics и полезен для Crashlytics (breadcrumbs).
4. В разделе **Crashlytics** нажмите «Enable Crashlytics» (если ещё не включён).

> Firebase configuration identifiers (API key, appId, projectId) не являются
> секретами по документации Firebase, но в этом репозитории они не хардкодятся:
> используйте `.env` / GitHub Secrets / локальные конфигурационные файлы.

## 2. Android

### Вариант A — вручную (соответствует текущему коду)

1. Скачайте `google-services.json` для Android-приложения и положите в
   `android/app/google-services.json` (файл в `.gitignore`).
2. В проекте уже есть всё необходимое:
   - `android/settings.gradle.kts` объявляет плагин
     `com.google.gms.google-services` версии `4.6.0`;
   - `android/app/build.gradle.kts` применяет его **только если**
     `android/app/google-services.json` существует. Без файла сборка не падает и
     Firebase просто не инициализируется.
3. Для загрузки ProGuard/R8 mapping-файлов и расширенной интеграции Crashlytics
   рекомендуется выполнить `flutterfire configure` (он добавит Gradle-плагин
   Crashlytics) либо добавить плагин Crashlytics вручную по официальной
   инструкции. Базовые отчёты Crashlytics работают и без него.
4. Соберите и запустите приложение на устройстве/эмуляторе с Google Play:

   ```bash
   flutter run
   ```

### Вариант B — через FlutterFire CLI (рекомендуется для новых проектов)

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

CLI создаст `android/app/google-services.json`, перезапишет шаблон
`lib/firebase_options.dart` реальными (несекретными) идентификаторами и добавит
нужные Gradle-плагины, включая Crashlytics. Приложение уже импортирует
`DefaultFirebaseOptions.currentPlatform`, поэтому после перезаписи файла
инициализация заработает без правок кода. При выборе платформ отметьте
Android/iOS/Web.

## 3. iOS

1. Скачайте `GoogleService-Info.plist` для iOS-приложения.
2. Положите файл в `ios/Runner/GoogleService-Info.plist` (в `.gitignore`).
3. Откройте `ios/Runner.xcworkspace` в Xcode, перетащите `GoogleService-Info.plist`
   в группу `Runner` и убедитесь, что в **Target Membership** стоит галочка
   `Runner` (файл должен попасть в Copy Bundle Resources). Без этого plist не
   попадёт в бандл и Firebase не инициализируется.
4. `flutterfire configure` делает шаги 1–3 автоматически (и добавляет
   provisioning/скрипты Crashlytics при необходимости).
5. Минимальная версия iOS в проекте — 15.0, что соответствует требованиям
   актуального Firebase SDK.
6. Запуск:

   ```bash
   flutter run -d <ios-device-id>
   ```

## 4. Web

Web-конфигурация передаётся во время сборки через dart-defines.

1. В Firebase Console откройте **Project settings → General → Your apps → Web
   app → SDK setup and configuration → Config** и скопируйте значения.
2. Создайте `.env` в корне проекта (он в `.gitignore`). В файле должны быть
   **только** переменные Firebase (не смешивайте с signing-секретами — см.
   `.env.example`):

   ```dotenv
   FIREBASE_ENABLED=true
   FIREBASE_WEB_API_KEY=AIza...
   FIREBASE_WEB_APP_ID=1:1234567890:web:abcdef123456
   FIREBASE_WEB_MESSAGING_SENDER_ID=1234567890
   FIREBASE_WEB_PROJECT_ID=my-emotional-diary
   FIREBASE_WEB_AUTH_DOMAIN=my-emotional-diary.firebaseapp.com
   FIREBASE_WEB_STORAGE_BUCKET=my-emotional-diary.firebasestorage.app
   FIREBASE_WEB_MEASUREMENT_ID=G-XXXXXXXXXX
   ```

3. Запуск и сборка:

   ```bash
   flutter run -d chrome --dart-define-from-file=.env
   flutter build web --release --dart-define-from-file=.env
   ```

4. Без `.env` команды `flutter run -d chrome` и `flutter build web --release`
   работают как обычно: `FirebaseBootstrap` видит пустые опции и не инициализирует
   Firebase (это же поведение используется в публичном CI).
5. FlutterFire сам подключает Firebase JS SDK для Analytics. Для отладки событий
   в DebugView на web включите debug mode (например, расширение Chrome
   «Google Analytics Debugger»).

Альтернатива: `flutterfire configure` перезапишет `lib/firebase_options.dart`
опциями всех платформ; тогда web-переменные из `.env` не понадобятся.

## 5. Проверка Analytics (DebugView)

1. Запустите debug-сборку на устройстве/эмуляторе (Android/iOS) или в Chrome.
2. Для Android включите debug-режим Firebase Analytics:

   ```bash
   adb shell setprop debug.firebase.analytics.app com.example.emotional_diary
   ```

   Для iOS добавьте аргумент `-FIRDebugEnabled` в Scheme → Run → Arguments.
3. Откройте Firebase Console → **Analytics → DebugView**.
4. Выполните действия в приложении:

   | Событие | Когда отправляется | Параметры |
   | --- | --- | --- |
   | `app_opened` | при создании `HomeScreen` (старт приложения) | — |
   | `mood_added` | после успешного сохранения записи в `AddMoodScreen` | `emotion` (имя значения enum, например `happy`), `intensity` (целое 1–10) |
   | `mood_deleted` | после подтверждённого успешного удаления в `JournalScreen` | — |
   | `weekly_report_viewed` | при каждом переходе на вкладку «Отчёт» (и при старте с `initialIndex: 1`) | — |

   Текст заметки в Analytics **не передаётся**.
5. События могут появиться в DebugView с задержкой до нескольких минут.
   Потоковые данные в реальном времени доступны в DebugView, агрегированные —
   в Realtime/Dashboard.

Код: `lib/core/analytics/analytics_service.dart` (абстракция
`AnalyticsService`, `FirebaseAnalyticsService`, `NoOpAnalyticsService`,
`analyticsServiceProvider`). Вызовы находятся в `HomeScreen`, `AddMoodScreen` и
`JournalScreen`.

## 6. Проверка Crashlytics

1. Запустите приложение на Android/iOS с настроенным Firebase (на web Crashlytics
   недоступен).
2. Откройте **Настройки** (иконка шестерёнки в AppBar) → убедитесь, что статус
   Crashlytics — «Подключено».
3. Нажмите **«Вызвать ошибку»** и подтвердите. Приложение отправит нефатальную
   ошибку `StateError('Test error triggered from Settings')` через
   `CrashReporter.recordError(..., reason: 'settings_test_error', fatal: false)`.
   На экране появится SnackBar «Тестовая ошибка отправлена в Crashlytics».
4. Полностью закройте и снова откройте приложение — Crashlytics отправляет отчёты
   при следующем запуске. Через несколько минут нефатальная ошибка появится в
   **Crashlytics → Non-fatal issues**.
5. Глобальные перехватчики (устанавливаются в `FirebaseBootstrap` только при
   активном Crashlytics):
   - `FlutterError.onError` — сохраняет прежний обработчик и вызывает
     `CrashReporter.recordError(..., fatal: false)`;
   - `PlatformDispatcher.instance.onError` — вызывает
     `CrashReporter.recordError(..., fatal: true)` и возвращает `true`.
6. Нефатальные ошибки сохранения/удаления записи также отправляются через
   `recordError` с причинами `add_mood_failed` / `delete_mood_failed`.

Код: `lib/core/crash_reporting/crash_reporter.dart`,
`lib/core/firebase/firebase_bootstrap.dart`,
`lib/features/settings/presentation/screens/settings_screen.dart`.

### Отладка Crashlytics

- Android: `adb shell setprop log.tag.FirebaseCrashlytics DEBUG` и
  `adb logcat -s FirebaseCrashlytics`.
- iOS: добавьте `-FIRDebugEnabled` в аргументы запуска схемы.
- Если в настройках статус «Не настроено»: проверьте наличие
  `google-services.json` / `GoogleService-Info.plist` (и Membership в Xcode),
  либо `FIREBASE_WEB_*` для web, и посмотрите сообщения `FirebaseBootstrap` в
  логе (`Firebase is not configured...`).

## 7. Безопасность и приватность

- Не коммитьте `.env`, `android/key.properties`, `*.jks`, `*.keystore`,
  `google-services.json`, `GoogleService-Info.plist` — они в `.gitignore`.
- `.env` с `FIREBASE_WEB_*` можно передавать в `--dart-define-from-file`; файлы с
  паролями подписи передавайте только через переменные окружения/CI-секреты.
- В события Analytics не попадают заметки пользователя и другие персональные
  данные — только эмоция и интенсивность.
- Для полного отключения телеметрии соберите приложение с
  `--dart-define=FIREBASE_ENABLED=false`.
- В публичном CI секреты не требуются: web-сборка и тесты проходят без Firebase,
  а приложение использует no-op реализации.
