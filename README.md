# -assignment-two-flutter-UI-Moin-Uddin-Chisty-2210238

Mobile app (CSE464) course assignment 2.

StudyFlow is a Flutter study planner with four pages: Home, Tasks, Profile, and
Progress. Use the bottom navigation to switch pages. The Profile page contains
the requested student details, and tasks can be searched, sorted, added, and
marked complete. Task changes are shared across Home, Tasks, and Progress for
the current app session.

## Run

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter test
```

## Manual Netlify deploy

```sh
flutter build web --base-href /
```

Upload the generated `build/web` folder to Netlify.

Record the mobile demo separately and attach it to the Google Classroom
submission; do not add the video to this repository.
