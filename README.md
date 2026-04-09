## Ball Jump (Flutter)

Мини-игра в стиле Doodle Jump: мяч прыгает по платформам, управление по горизонтали — наклоном устройства. Падение на нижний край экрана = поражение. Есть счёт и рекорд (SharedPreferences).

### Игровая логика

- **Прыжок**: тап по экрану работает **только когда мяч стоит на платформе** (чтобы нельзя было “спамить” в воздухе).
- **Горизонтальное управление**: акселерометр (`sensors_plus`), отклик сделан максимально резким.
- **Платформы**: движутся вниз и “пинг-понгом” слева направо. Респавн платформ сделан так, чтобы расстояние между ближайшими было достижимо по высоте прыжка.
- **Счёт**: растёт по мере “продвижения вверх” (как пройденная дистанция).

### Экраны (5)

- `StartPage`: меню (Играть / Настройки / Как играть / Об игре / Выйти)
- `GamePage`: игровая сцена
- `SettingsPage`: цвета шарика/платформ и скорость платформ вниз + рекорд
- `HowToPlayPage`
- `AboutPage`

### Архитектура и структура

- **Папки**: `lib/core`, `lib/features`
- **Barrel exports**: почти всегда достаточно `import 'package:physics/core/core.dart';` и `import 'package:physics/features/features.dart';`
- **ViewModel**: `ChangeNotifier` (`GameViewModel`) — связь UI ↔ логика.
- **Физика**: отдельный движок `GamePhysicsEngine` + конфиг `GameConfig`.

Полезные места:
- **Дефолтные настройки (цвета/скорость)**: `lib/core/models/game_settings.dart`
- **Дефолтные параметры физики**: `lib/features/game/physics/game_config.dart`
- **Логи**: `AppLogger` + `RouteLogObserver` (логируются переходы роутера и важные события игры)

### Запуск

```bash
flutter pub get
flutter run
```

## Генерации (ObjectBox/AutoRoute)

```bash
dart run build_runner build --delete-conflicting-outputs
```
