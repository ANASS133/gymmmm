# FORGE Mastery Level JSON Schema Specification

This document defines the schema and validation rules for the JSON-driven workout leveling engine in the FORGE Fitness application.

Track JSON files are loaded from `assets/levels/`:
- `assets/levels/home_pushups.json` (Track ID: `home_pushups`)
- `assets/levels/home_pullups.json` (Track ID: `home_pullups`)
- `assets/levels/gym_legs.json` (Track ID: `gym_legs`)
- `assets/levels/gym_push.json` (Track ID: `gym_push`)
- `assets/levels/gym_pull.json` (Track ID: `gym_pull`)

Each file represents an independent mastery track containing sequential levels organized into sections. When a track is completely provided, it contains exactly 80 levels (400 levels total across all 5 tracks).

---

## 1. Top-Level Track Schema

| Field | Type | Required | Description |
|---|---|---|---|
| `schemaVersion` | `integer` | Yes | Schema version number (currently `1`). |
| `trackId` | `string` | Yes | Unique track ID: `home_pushups`, `home_pullups`, `gym_legs`, `gym_push`, or `gym_pull`. |
| `trackName` | `string` | Yes | Human-readable track title (e.g. `Push-up Mastery`, `Legs Mastery`). |
| `category` | `string` | Yes | Category identifier: `home` or `gym`. |
| `version` | `integer` | Yes | Track definition version number for change detection and versioning. |
| `sections` | `array` | Yes | Ordered list of section definitions. |
| `levels` | `array` | Yes | Ordered list of level definitions. |

---

## 2. Section Schema (`sections[]`)

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | `string` | Yes | Unique section ID (e.g., `sec_beginner_1`). |
| `title` | `string` | Yes | Section title (e.g., `Section 1: Beginner 1`). |
| `subtitle` | `string` | No | Short descriptive summary of section focus. |
| `order` | `integer` | Yes | 1-based display sequence order. |
| `levelStart` | `integer` | Yes | Starting level number (inclusive). |
| `levelEnd` | `integer` | Yes | Ending level number (inclusive). |

---

## 3. Level Schema (`levels[]`)

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | `string` | Yes | Globally unique level ID (e.g., `hp_lvl_01`). |
| `number` | `integer` | Yes | 1-based sequential level number (`1, 2, ..., 80`). Must have no gaps or duplicates. |
| `sectionId` | `string` | Yes | Parent section ID matching one entry in `sections`. |
| `title` | `string` | Yes | Level title (e.g., `Wall Push-up Fundamentals`). |
| `description` | `string` | No | Objective or coaching cue for the level session. |
| `exercises` | `array` | Yes | Ordered list of exercises (execution order) in this session. |

---

## 4. Exercise Schema (`exercises[]`)

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | `string` | Yes | Stable exercise ID within the level (e.g., `ex_wall_pushups`). |
| `name` | `string` | Yes | Name of the exercise (e.g., `Wall Push-ups`, `Strict Pull-ups`). |
| `sets` | `integer` | Yes | Number of required sets (must be >= 1). |
| `targetReps` | `integer` | No | Required repetitions per set (null for pure static holds). |
| `targetHoldSeconds` | `integer` | No | Required hold time per set in seconds (for static holds). |
| `targetWeightKg` | `number` | No | Required external load per set in kg (null or 0 for bodyweight). |
| `targetAssistanceKg` | `number` | No | Required assistance in kg (maximum allowed assistance; less is harder). |
| `perSide` | `boolean` | No | True if sets must be performed on both sides independently. Default: `false`. |
| `category` | `string` | No | Exercise category (e.g., `Calisthenics`, `Strength`, `Skill`). Default: `Strength`. |
| `equipment` | `string` | No | Equipment needed (e.g., `Bodyweight`, `Pull-up bar`, `Barbell`). |
| `notes` | `string` | No | Technique, tempo, or form cues. |

---

## 5. Illustrative Schema Example (NOT loaded as a real level)

```json
{
  "schemaVersion": 1,
  "trackId": "home_pushups",
  "trackName": "Push-up Mastery",
  "category": "home",
  "version": 1,
  "sections": [
    {
      "id": "sec_b1",
      "title": "Section 1: Baseline Strength",
      "subtitle": "Shoulder stability and baseline pushing power",
      "order": 1,
      "levelStart": 1,
      "levelEnd": 2
    }
  ],
  "levels": [
    {
      "id": "sample_hp_01",
      "number": 1,
      "sectionId": "sec_b1",
      "title": "Wall Push-up Fundamentals",
      "description": "Establish steady scapular rhythm and core engagement.",
      "exercises": [
        {
          "id": "sample_ex_01",
          "name": "Wall Push-ups",
          "sets": 3,
          "targetReps": 10,
          "targetHoldSeconds": null,
          "targetWeightKg": null,
          "targetAssistanceKg": null,
          "perSide": false,
          "category": "Calisthenics",
          "equipment": "Wall",
          "notes": "Keep body in a rigid plank with elbows at 45 degrees."
        }
      ]
    }
  ]
}
```

---

## 6. Evaluation Rules
1. Every exercise in the level must be completed.
2. Every set must satisfy: `reps >= targetReps`, `holdSeconds >= targetHoldSeconds`, `weightKg >= targetWeightKg`, and `assistanceKg <= targetAssistanceKg` (when defined).
3. All sets must qualify during the **same workout attempt**.
4. The attempt must be explicitly completed and saved; abandoning fails the attempt.
5. Level 1 unlocks automatically; Level $N+1$ unlocks only when Level $N$ is passed.
