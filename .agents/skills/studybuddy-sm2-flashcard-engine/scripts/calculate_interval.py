#!/usr/bin/env python3
"""
StudyBuddy SM-2 Spaced Repetition Calculator Helper.
Computes next interval, repetition count, and updated ease factor based on grade.
"""

import argparse
import sys

def calculate_sm2(repetitions: int, interval: int, ease_factor: float, grade: int):
    # Clamp initial ease factor
    ease_factor = max(1.3, min(2.5, ease_factor))
    
    # Calculate updated ease factor
    new_ef = ease_factor + (0.1 - (5 - grade) * (0.08 + (5 - grade) * 0.02))
    new_ef = max(1.3, min(2.5, new_ef))
    
    if grade < 3:
        new_reps = 0
        new_interval = 1
    else:
        if repetitions == 0:
            new_interval = 1
        elif repetitions == 1:
            new_interval = 6
        else:
            new_interval = round(interval * new_ef)
        new_reps = repetitions + 1
        
    return {
        "repetitions": new_reps,
        "interval_days": new_interval,
        "ease_factor": round(new_ef, 4),
    }

def main():
    parser = argparse.ArgumentParser(description="Calculate SM-2 interval for StudyBuddy flashcards")
    parser.add_argument("--repetitions", type=int, default=0, help="Current consecutive successful reviews")
    parser.add_argument("--interval", type=int, default=1, help="Current interval in days")
    parser.add_argument("--ease", type=float, default=2.5, help="Current card ease factor (1.3 to 2.5)")
    parser.add_argument("--grade", type=int, required=True, choices=[0, 1, 2, 3, 4, 5], help="Recall quality score (0-5)")
    args = parser.parse_args()

    result = calculate_sm2(args.repetitions, args.interval, args.ease, args.grade)
    print(f"SM-2 Result -> Repetitions: {result['repetitions']}, Next Interval: {result['interval_days']} days, Ease Factor: {result['ease_factor']}")

if __name__ == "__main__":
    main()
