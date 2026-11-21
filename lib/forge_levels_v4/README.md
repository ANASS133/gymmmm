# FORGE 400 Levels — V3 (no duplicate sessions)

- 5 tracks × 80 levels = 400 levels.
- Full 4–7 exercise sessions; same-attempt completion and the existing sequential unlock rules retained.
- 51 identical adjacent level prescriptions from V2 were corrected.
- Every level now has a unique exercise + sets + target prescription within its track.
- Changes mostly increase repetitions on one or two exercises, or hold durations; existing exercise IDs, exercise order, sets, assists, and load percentages are preserved.
- Exercise reuse across levels is intentional: it supports measuring real progress and Smart Skipping. A different challenge is not necessarily a different exercise.

## Important: actual gym kg
Gym exercise load fields remain `baseline_percentage`, because no personal per-exercise starting weights were supplied. A 100% prescription is the athlete's verified working baseline, **not 0 kg**. App must ask for the baseline of each weighted exercise and calculate `target_kg = baseline_kg * percent / 100`, rounding to realistic available gym increments. Show actual kg in the UI, including whether a dumbbell amount is per hand. Reevaluate after rounding; distinct percentage targets can resolve to the same available weight, but session target differences are preserved.

## Compatibility and imports
- `schema_version` is still 1; `program_version` is 3.0.0.
- Treat this as a new program version; do not silently replace completed workout snapshots or reset progress.
- Smart Skipping is an app-side behavior; these JSON files alone do not implement it.
- These JSONs do not prescribe individual safe weights or assure advanced skill achievement.

## Validation
All files were JSON parsed; checked 80 sequential levels per track, 4–7 exercises each, unique target signatures within each track, and unchanged exercise IDs/sets/load structures versus V2.


## V3.1 arm-volume update
- `gym_push.json`: Triceps Pushdown 3 sets plus Overhead Cable Triceps Extension 2 sets per level (5 direct triceps isolation sets).
- `gym_pull.json`: existing Biceps/Hammer Curl 3 sets plus the complementary curl variation 2 sets per level (5 direct biceps isolation sets).
- 7 prescribed exercises per Gym Push/Pull level; other 3 tracks unchanged from V3.
- Each exercise uses its own user-verified baseline. New exercise: `overhead_triceps_extension` (add to Flutter exercise library if missing).
- Gym Push/Gym Pull program version 3.1.0; do not silently override active/historical sessions or prior level requirements.
- This is a proposed volume increase; adjust if recovery or joints do not tolerate it.
