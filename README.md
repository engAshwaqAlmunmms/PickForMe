# 🎡 Pick for Me

**Less Thinking. More Living!**

Pick for Me is a playful iOS app that helps you decide what to do today. Choose **At Home**, **Go Out** or **Surprise Me**, spin a colorful wheel, and get an activity with a small mission to start right away.

## Features

- 🎡 **A real spinning wheel.** It is drawn natively in SwiftUI and slows down with an ease-out animation. The pointer always lands on the picked activity.
- 🏠🌎✨ **Three modes**: At Home, Go Out, and Surprise Me (a fair mix of both).
- ♾️ **Endless ideas**: 300+ built-in activities, plus a generator that keeps creating new ones.
- 📋 **Result and details screens**: a mini mission, duration, difficulty, required items and steps.
- 🕘 **History**: every pick is saved with a Completed or Not Completed status. Entries stay even if you delete the activity.
- ✏️ **Manage activities**: add, edit, enable or disable, and delete activities, with an emoji picker. The wheel updates right away.
- 🎉 Confetti, haptics, an optional spin sound with mute, and empty states.
- 💾 Everything is stored on the device with **SwiftData**. No account and no backend.
- 🌍 **English and Arabic**: the interface, all 305 activities and the endless ideas are translated, with a right-to-left layout in Arabic. The app follows the phone's language, and a **Language** button opens iOS Settings so you can pick the app's language.
- 🌙 **Light and dark mode**, with an Appearance setting (System, Light, Dark).

> No Favorites. The app intentionally has only three tabs: **Home · History · Manage**.

## Requirements

- Xcode 16 or later
- iOS 17 or later

## Getting started

```bash
git clone https://github.com/engAshwaqAlmunmms/PickForMe.git
open PickForMe/PickForMe.xcodeproj
```

Choose an iPhone simulator and press **⌘R**. To run the tests, press **⌘U**.

## Project structure

```
PickForMe/
├── App/                  # App entry, coordinator, tab root
├── Core/
│   ├── DesignSystem/     # Colors, typography, spacing, reusable components
│   ├── Models/           # Activity, ActivityHistory (SwiftData), value types
│   ├── Engine/           # Wheel geometry, spin engine, deck composer, idea generator
│   ├── Storage/          # SwiftData container and first-launch seeding
│   └── Utilities/
├── Features/             # Home, Wheel, Result, ActivityDetails, History, ManageActivities
└── Resources/            # Activities.json, Assets.xcassets
PickForMeTests/           # Unit tests
Scripts/                  # Activity library sources and JSON generator
```

## How the wheel picks

1. `DeckComposer` chooses up to 8 activities for the round. It never repeats an activity, gives activities you picked recently a rest, splits Surprise Me evenly, and mixes in endless ideas when that setting is on.
2. `SpinEngine` picks the winner at random first.
3. `WheelGeometry` works out the exact stopping angle so the pointer lands inside the winning slice. It adds 5 to 7 full turns, and the wheel always spins forward.
4. The view animates to that angle with an ease-out curve, then the app shows the result and saves it to History.

Unit tests check across thousands of random spins that the pointer always lands on the chosen activity.

## Editing the default activity library

The built-in activities are kept in `Scripts/activities_at_home.txt` and `Scripts/activities_go_out.txt`, one activity per line. Their Arabic translations are in the matching `.ar.txt` files, line by line in the same order. After editing them, regenerate the JSON:

```bash
python3 Scripts/generate_activities.py
```

## Branches

Each feature was built on its own branch, and each branch has its own pull request:

| Branch | What it adds |
| --- | --- |
| `feature/foundation` | Xcode project, design system, models, SwiftData, 300+ seed activities |
| `feature/home` | Tab bar, Home screen, category cards, Recently Picked |
| `feature/wheel-engine` | Native wheel, angle math, spin animation, haptics and sound |
| `feature/result-and-details` | Result screen with confetti, Activity Details, marking an activity done |
| `feature/history` | History list grouped by day, details, deletion, empty state |
| `feature/manage-activities` | Add, edit, delete, enable and disable activities, emoji picker, validation |
| `feature/endless-activities` | Endless idea generator mixed into the wheel |
| `feature/polish-and-tests` | Accessibility, settings, more tests |
| `feature/dark-mode` | Adaptive colors and an Appearance setting |
| `feature/arabic-localization` | Arabic for the interface, activities and ideas, a Language button, RTL |
