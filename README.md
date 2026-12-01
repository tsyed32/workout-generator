# GymApp

An iPhone app for gym-goers and gym newbies. Tell it what equipment you have, how
much time you've got, what you want to train, and your experience level — it builds
a workout routine that fits.

This is the MVP: a fully offline, rule-based workout generator. No accounts, no
backend, no API keys.

## Features

- Pick from 9 equipment types, including bodyweight
- Set your available time (10–120 min)
- Choose a training focus: Full Body, Chest, Back, Shoulders, Arms, Legs, or Core
- Pick your level: Beginner, Intermediate, or Advanced
- Generates a balanced routine that fits your time budget, with sets × reps, rest,
  target muscle, and a how-to tip per exercise
- Regenerate for a fresh variation

## Requirements

- macOS with **Xcode 16.2+**
- iOS 17.0+ Simulator or device

## Run it

1. Open `GymApp.xcodeproj` in Xcode.
2. Choose an iPhone Simulator (e.g. iPhone 16) from the scheme selector at the top.
3. Press **Run** (⌘R).

### From the command line

```bash
xcodebuild -project GymApp.xcodeproj -scheme GymApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' build
```

## Project structure

```
GymApp/
  GymAppApp.swift              App entry point
  Models/                      Equipment, MuscleGroup, TrainingFocus, ExperienceLevel, Exercise, Workout
  Data/ExerciseDatabase.swift  Built-in exercise catalog
  Engine/WorkoutGenerator.swift  Rule-based routine generator
  ViewModels/                  GeneratorViewModel (@Observable)
  Views/                       SetupView, WorkoutView
  Components/                  WorkoutExerciseCard
```

## How generation works

The generator filters the exercise catalog to movements you can actually do
(required equipment available, difficulty at or below your level, matching the
chosen focus), buckets them by muscle group, then round-robins across the target
muscles to keep the routine balanced. It keeps adding exercises until the estimated
time (working sets + rest + a short warm-up) fills your available time. Reps, sets,
and rest scale with your experience level.

## Out of scope

Saving workouts, logging sets, rest timers, history, progress charts, accounts,
AI-generated routines, and App Store distribution.
