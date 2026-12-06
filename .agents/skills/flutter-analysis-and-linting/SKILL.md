---
name: flutter-analysis-and-linting
description: >-
  Official procedure for analyzing Dart & Flutter source code, resolving
  static analyzer diagnostics, applying automated fixes with dart fix, and
  running the project test suite with package:test and flutter_test.
---

# Flutter Analysis, Linting & Testing Workflow

This skill encapsulates the official Flutter & Dart tooling procedures for ensuring code hygiene, adhering to Effective Dart guidelines, and validating widget and unit test coverage.

## When to Use
Use this skill when:
- Verifying code quality before completing a feature branch or commit.
- Resolving analyzer warnings, unused imports, or deprecated API usages.
- Running unit, widget, or integration tests across the Flutter workspace.
- Formatting Dart files according to the official style guide.

---

## Standard Procedures

### Step 1: Run Static Analysis
Execute the Dart analyzer across the workspace to catch syntax, type, and lint issues:
```bash
flutter analyze
```
Analyze specific target files:
```bash
dart analyze lib/main.dart
```

### Step 2: Apply Automated Fixes
When `flutter analyze` reports fixable deprecations or formatting violations, apply automated fixes:
```bash
dart fix --dry-run
dart fix --apply
```

### Step 3: Idiomatic Code Formatting
Format all Dart files in `lib/` and `test/` to conform to the 80-column standard with trailing commas:
```bash
dart format lib/ test/
```

### Step 4: Execute Test Suite
Run all unit and widget tests:
```bash
flutter test
```
To run tests with coverage metrics:
```bash
flutter test --coverage
```
