# Jules Scope — PixelPet

**Status: BUG FIXES + TESTS ONLY (as of 2026-02-25)**

This app is stable. Jules should only create issues for:

## Allowed
- Security vulnerabilities
- Crash-causing bugs
- Build errors or warnings
- Missing test coverage for existing logic

## Not Allowed — Do NOT create issues for:
- Performance comments or TODOs (e.g., "// PERF: Consider caching")
- Dependency audit reports (DEPENDENCY_REPORT.md)
- UI polish or accessibility tweaks
- Refactoring or code cleanup
- New features
- Speculative optimizations without measured impact

If you're writing a comment instead of fixing something, don't open a PR.

## Daily Routines
- **Test coverage nudge:** Each day, pick 1–2 low-coverage modules and add or suggest tests, favoring performance-critical paths (API handlers, rendering, data transforms). Automated via `suggested_tasks.py`.
