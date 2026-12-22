# Fastlane — бета-дистрибуция (Android / iOS)

В корне проекта лежит `fastlane/Fastfile` с двумя lanes:

| Lane | Что делает | Куда загружает |
| --- | --- | --- |
| `beta_android` | `flutter build apk --release` | Firebase App Distribution |
| `beta_ios` | `flutter build ipa --release` (подписанный) | TestFlight |

> Fastlane — **опциональный** путь дистрибуции. Штатный CI (`.github/workflows/flutter-ci.yml`)
> и релизный workflow (`.github/workflows/flutter-release.yml`) работают без Fastlane
> и без секретов. Для `beta_ios` нужен macOS с Xcode; `beta_android` работает на
> любой машине с Flutter, Ruby и Android SDK.

## 1. Установка

Требования: Ruby 3.x, Bundler, Flutter 3.50.x, Android SDK (для Android) или
macOS + Xcode + CocoaPods (для iOS).

```bash
gem install bundler
bundle install
```

`Gemfile` подключает `fastlane` и `fastlane-plugin-firebase_app_distribution`.

## 2. Переменные окружения

Скопируйте нужные переменные из `.env.example` в окружение CI/локальной машины.
Реальные значения не коммитятся (`.env*`, `key.properties`, `*.jks` — в `.gitignore`).

### Android (`beta_android`)

| Переменная | Назначение |
| --- | --- |
| `FIREBASE_APP_ID_ANDROID` | Firebase Android App ID (`1:...:android:...`) |
| `FIREBASE_TOKEN` | Токен Firebase CLI (`firebase login:ci`), если не используется `firebase login` |
| `FIREBASE_TESTERS_GROUPS` | Группы тестировщиков через запятую (по умолчанию `testers`) |
| `FIREBASE_TESTERS` | Необязательный список e-mail тестировщиков |
| `RELEASE_NOTES` | Необязательные заметки к сборке |

Для подписи release-APK используется тот же механизм, что и в CI:
`android/key.properties` + keystore-файл (`android/app/upload-keystore.jks`).
Если `key.properties` отсутствует, Gradle подпишет APK debug-ключом (годится
только для локальной проверки, не для Firebase App Distribution в команде).
Шаблон `android/key.properties`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```

Чтобы включить Firebase на Android, положите `android/app/google-services.json`.
Gradle применит плагин `com.google.gms.google-services` только если этот файл
существует; без файла сборка продолжится без Firebase.

### iOS (`beta_ios`)

| Переменная | Назначение |
| --- | --- |
| `IOS_TEAM_ID` | Apple Developer Team ID |
| `IOS_BUNDLE_ID` | Bundle ID приложения (по умолчанию `com.example.emotionalDiary`) |
| `APP_STORE_CONNECT_KEY_ID` | ID ключа App Store Connect API |
| `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID ключа App Store Connect API |
| `APP_STORE_CONNECT_API_KEY_BASE64` | Содержимое `.p8`-ключа в base64 |
| `IOS_MATCH_GIT_URL` | Необязательно: git-репозиторий сертификатов fastlane match |
| `IOS_MATCH_PASSWORD` | Необязательно: пароль match (lane передаёт его как `MATCH_PASSWORD`) |
| `IOS_EXPORT_OPTIONS_PLIST` | Необязательно: путь к ExportOptions plist (по умолчанию `ios/ExportOptions.plist`) |

Если `IOS_MATCH_GIT_URL` и `IOS_MATCH_PASSWORD` заданы, lane выполнит
`sync_code_signing(type: "appstore")` и установит сертификат/профиль. Без них
используются сертификат и provisioning profile, уже установленные на Mac.

`ios/ExportOptions.plist` не хранится в репозитории (он зависит от Team ID и
профиля). Пример для ручной подписи:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key>
  <string>app-store</string>
  <key>signingStyle</key>
  <string>manual</string>
  <key>teamID</key>
  <string>YOUR_TEAM_ID</string>
  <key>provisioningProfiles</key>
  <dict>
    <key>com.example.emotionalDiary</key>
    <string>Emotional Diary AppStore Profile</string>
  </dict>
  <key>uploadSymbols</key>
  <true/>
</dict>
</plist>
```

Bundle ID `com.example.emotionalDiary` — значение из шаблона Flutter. Замените его
на свой идентификатор в Xcode (`Runner` → Signing & Capabilities) и в
`IOS_BUNDLE_ID`/профиле.

## 3. Запуск

```bash
# Android: APK + Firebase App Distribution
bundle exec fastlane beta_android

# iOS: IPA + TestFlight (только macOS)
bundle exec fastlane beta_ios
```

Для `beta_android` без `FIREBASE_TOKEN` заранее выполните `firebase login`.
Для `beta_ios` без App Store Connect API key заранее настройте доступ к
TestFlight в связке ключей macOS.

## 4. Отличия от GitHub Actions

- `flutter-release.yml` собирает APK/IPA на GitHub-раннерах и прикладывает файлы к
  GitHub Release; Fastlane дополнительно умеет загружать сборки в Firebase App
  Distribution и TestFlight.
- В GitHub Actions подпись Android настраивается секретами
  `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`; iOS — секретами `IOS_CERTIFICATE_P12_BASE64`,
  `IOS_CERTIFICATE_PASSWORD`, `IOS_PROVISIONING_PROFILE_BASE64`, `IOS_TEAM_ID`.
- Для Firebase App Distribution через GitHub Actions можно добавить официальный
  `wzieba/Firebase-Distribution-Github-Action` или вызывать
  `bundle exec fastlane beta_android` после установки Ruby-зависимостей.
