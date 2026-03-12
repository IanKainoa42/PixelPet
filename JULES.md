# Jules Scope — PixelPet

**Status: BUG FIXES + TESTS ONLY (as of 2026-02-25)**

This app is stable. Jules should only create issues for:

## Allowed
- Daily test coverage nudge: Pick 1-2 low-coverage modules and add or suggest tests, favoring performance-critical paths (API handlers, rendering, data transforms).
- Security vulnerabilities
- Crash-causing bugs
- Build errors or warnings
- Missing test coverage for existing logic
- Resolving performance comments and TODOs (e.g., "// PERF: Consider caching" or "// TODO:") surfaced by `suggested_tasks.py`
  - *Directive*: Merge at least one micro-fix daily (resolving a `TODO` or `PERF` comment related to speed/memory) to keep the backlog from bloating.

## Not Allowed — Do NOT create issues for:
- Dependency audit reports (DEPENDENCY_REPORT.md)
- UI polish or accessibility tweaks
- Refactoring or code cleanup
- New features
- Speculative optimizations without measured impact

If you're writing a comment instead of fixing something, don't open a PR.
