---
name: stitch-design-token-sync
description: >-
  Official procedure for querying the Google Stitch MCP server, extracting
  DESIGN.md tokens, and synchronizing design palettes into Flutter ColorScheme
  and ThemeData code.
---

# Stitch Design Token Synchronization

This skill defines the workflow for extracting design DNA from Google Stitch via the Stitch Model Context Protocol (MCP) server and translating tokens into idiomatic Flutter themes.

## When to Use
Use this skill when:
- Pulling updated color palettes or typography tokens from a Google Stitch project.
- Converting Stitch `DESIGN.md` files into Flutter `ThemeData` and `ColorScheme`.
- Aligning widget styling with the "Material 3 Academic Clarity" design system.

---

## Synchronization Procedure

### Step 1: Query the Stitch MCP Server
Query the connected Stitch MCP server to list projects and fetch the target project's design system:
```text
mcp: stitch -> list_projects
mcp: stitch -> get_project_design_system { "projectId": "<PROJECT_ID>" }
```

### Step 2: Parse Tokens from DESIGN.md
Extract the core hex color tokens from the YAML frontmatter of `DESIGN.md`:
- `primary`: Map to `ColorScheme.light().primary`
- `secondary`: Map to `ColorScheme.light().secondary`
- `tertiary`: Map to `ColorScheme.light().tertiary`
- `surface`: Map to `ColorScheme.light().surface`
- `surface-container`: Map to `ColorScheme.light().surfaceContainer`
- `error`: Map to `ColorScheme.light().error`

### Step 3: Generate Flutter Theme Code
Inject the mapped colors into `lib/core/theme/app_theme.dart`:
```dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: Color(0xFF3B5BF5),
        onPrimary: Colors.white,
        secondary: Color(0xFF10B981),
        onSecondary: Colors.white,
        error: Color(0xFFEF4444),
        onError: Colors.white,
        surface: Color(0xFFF8FAFC),
        onSurface: Color(0xFF0F172A),
      ),
      fontFamily: 'Inter',
    );
  }
}
```
