# Fitness Tracking App

A mobile app to track workouts, calories and goals, built with Flutter. One
codebase targets Android and iOS. All data is saved on the device, so it works
offline and needs no account.

![Today, adding a workout, and the weekly history](docs/screens.png)

*Screenshots are from the browser preview, with made-up entries.*

## Features

- **Workouts:** add, edit and delete workouts with type, duration, date and
  calories burned. Deleting can be undone.
- **Calories:** log food, and see calories eaten, burned and net for any day.
- **Goals:** a daily food limit, daily calories burned, weekly workout minutes
  and weekly number of workouts. Each one is optional.
- **Today:** the day's calories, goal progress and workouts on one screen.
- **History:** a chart for each week, Monday to Sunday. Tap a day for its details.
- Light and dark mode follow the phone's setting.

## Run it

Requires [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```bash
flutter pub get
flutter run              # on a connected phone or emulator
flutter run -d chrome    # preview in the browser
```

Android needs the Android SDK. iOS needs a Mac with Xcode, and has not been built
yet. The Chrome preview opens a temporary profile, so its data is lost when you close it.

## Calorie estimates

You can always type your own number. If you enter your weight, the app can suggest
one, and marks it as an estimate:

> calories = MET × weight in kg × hours

For example, 30 minutes of running at 70 kg is 9.3 × 70 × 0.5 ≈ 326 kcal.

MET values describe how hard an activity is. They come from the
[2024 Adult Compendium of Physical Activities](https://pacompendium.com)
(Herrmann et al., *Journal of Sport and Health Science*, 2024;13(1):6-12):

| Activity | MET | Code | Activity | MET | Code |
| --- | --- | --- | --- | --- | --- |
| Walking | 3.8 | 17190 | Elliptical | 5.0 | 02048 |
| Running, 6 mph | 9.3 | 12050 | Yoga | 2.3 | 02175 |
| Cycling | 7.0 | 01014 | Skipping rope | 11.8 | 15551 |
| Swimming, slow laps | 5.8 | 18240 | Football, casual | 7.0 | 15610 |
| Strength training | 3.5 | 02054 | Cricket | 4.8 | 15150 |
| Circuit training | 5.0 | 02035 | Badminton, social | 5.5 | 15030 |

**These are rough averages, not measurements.** Speed, age, fitness and body type
all change the real number. The app does not give medical or diet advice.

*Net* is calories eaten minus calories burned in logged workouts. It leaves out
the energy your body uses at rest, so it does not show whether you will gain or
lose weight.

## How it works

| File | Job |
| --- | --- |
| `lib/models.dart` | Workouts, food, goals, and how they are saved as JSON |
| `lib/calculations.dart` | Estimates, day and week totals, goal progress |
| `lib/storage.dart` | Reads and writes the data on the device |
| `lib/store.dart` | Holds the current data and saves every change |
| `lib/screens/` | The five screens and their forms |
| `lib/widgets/` | Shared parts, including the weekly chart |

If the saved data can't be read, the app says so, keeps a copy and starts empty.

## Tests

```bash
flutter analyze
flutter test
```

The 29 tests cover the calculations, saving and reloading, and the main screens on
a small phone size with normal and large text.

The main flows were also tried in Chrome at phone size: adding, editing, deleting
and restoring entries, setting goals, the weekly chart, dark mode, closing and
reopening the app, and logging food with the network off.

**Not tested yet:** a real phone or an emulator. The Android app is built on GitHub
for each push. The iOS version has never been built.

## Limitations

- Food calories are typed in by hand. There is no food database or barcode scanner.
- The estimate uses one typical intensity for each activity.
- Data stays on one device. There is no sync or export, and uninstalling the app
  can erase it.
- The data is not encrypted by the app.

## License

[MIT](LICENSE)
