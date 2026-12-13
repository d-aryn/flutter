# Workout plans

A multi-screen Flutter app for finding group workouts and joining them.

**Domain.** A *workout* is one group session: it has a title, a type (Strength,
Cardio, Yoga, Boxing, Swimming), a start time, a venue and a maximum number of
participants. People join with the name from their profile until the session is
full. An *online* workout (for example boxing basics over a video call) has a meeting link
instead of a venue address, and the form validates it as a link.
All data lives in memory and is reset from the drawer.

## Screenshots

| Phone, light | Phone, dark | Tablet, grid |
| --- | --- | --- |
| ![Phone light](screenshots/phone_light.png) | ![Phone dark](screenshots/phone_dark.png) | ![Tablet grid](screenshots/tablet_grid.png) |

## Structure

```
lib/
  main.dart              MyApp: theme, ThemeMode, routes
  routes.dart            Routes constants, argument classes, onGenerateRoute
  models/workout.dart    WorkoutType enum, Workout, sealed Countdown
  models/profile.dart    Profile
  data/seed.dart         twelve seed workouts, dates relative to today
  utils/format.dart      18 Oct, 10:00 – no packages
  screens/               shell, three tabs, detail, form
  widgets/               card, avatar badge, list/grid, empty state, confirm dialog
```

## Decisions

The list of workouts and the profile live in the State of `HomeShell`, the one
widget above all three tabs, so every tab sees the same data and changes travel up
through callbacks instead of being copied around. The detail screen takes callbacks
in its route arguments because it changes a workout that the shell owns (join,
edit, delete) while the shell is still on screen underneath it. The form returns its
result through `Navigator.pop`, because it is a question with one answer: the
caller either gets a saved `Workout` or `null` and decides what to do with it. The
list switches to a grid with `LayoutBuilder` rather than `MediaQuery`, because what
matters is the width the widget is given, not the width of the whole screen. The
form's `PopScope` compares every current value — the text controllers, type, date,
time and the online switch — with the values the form opened with, so it only asks
"Discard changes?" when something really changed. With week 9's tools I would move
the workout list out of the shell into a shared state object and keep it on the
device, so the data survives a restart instead of resetting every time.
