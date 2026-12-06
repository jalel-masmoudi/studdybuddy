---
name: studybuddy-sm2-flashcard-engine
description: >-
  Procedure for calculating SuperMemo-2 (SM-2) spaced repetition intervals,
  updating card ease factors, scaffolding new flashcard decks, and validating
  active recall state transitions for StudyBuddy AI.
---

# StudyBuddy SM-2 Flashcard Engine

This skill guides the agent through the mathematical procedure of the SuperMemo-2 (SM-2) algorithm for adaptive flashcard scheduling and deck data modeling in Flutter and Cloud Firestore.

## When to Use
Use this skill when:
- Creating or editing flashcard domain models or Firestore schema entities.
- Writing unit tests for the spaced repetition review workflow.
- Implementing review grade actions (`Again`, `Hard`, `Good`, `Easy`).
- Calculating next review dates based on student recall quality.

---

## The SM-2 Algorithm Procedure

### 1. Grade Input Mapping
Students grade their recall on a 4-button scale mapped to SM-2 numeric scores ($q \in [0, 5]$):
- **Again**: $q = 1$ (Incorrect recall; card lapsed, must repeat immediately)
- **Hard**: $q = 3$ (Correct recall with significant hesitation)
- **Good**: $q = 4$ (Correct recall after moderate reflection)
- **Easy**: $q = 5$ (Perfect instant recall with zero hesitation)

### 2. Ease Factor ($EF$) Calculation
The new Ease Factor is updated using the formula:
$$EF' = EF + (0.1 - (5 - q) \times (0.08 + (5 - q) \times 0.02))$$

- **Constraint**: If $EF' < 1.30$, clamp $EF' = 1.30$.
- **Constraint**: If $EF' > 2.50$, clamp $EF' = 2.50$.
- Default initial $EF$ for all new cards is $2.50$.

### 3. Repetition & Interval Calculation
- If $q < 3$ (Incorrect / Again):
  - $\text{repetitions}' = 0$
  - $\text{interval}' = 1\text{ day}$ (scheduled within same session or next day)
- If $q \ge 3$ (Successful recall):
  - If $\text{repetitions} == 0$: $\text{interval}' = 1\text{ day}$
  - If $\text{repetitions} == 1$: $\text{interval}' = 6\text{ days}$
  - If $\text{repetitions} \ge 2$: $\text{interval}' = \text{round}(\text{interval} \times EF')$
  - $\text{repetitions}' = \text{repetitions} + 1$

---

## Helper Script
To verify or calculate an interval programmatically, run:
```bash
python .agents/skills/studybuddy-sm2-flashcard-engine/scripts/calculate_interval.py --repetitions 2 --interval 6 --ease 2.5 --grade 4
```
