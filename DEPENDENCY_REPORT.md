# Dependency & Security Audit Report

## Audit History

| Date | Auditor | Findings | Actions |
| :--- | :--- | :--- | :--- |
| 2026-03-13 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-03-07 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-03-06 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-02-26 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-02-24 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-02-20 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-02-14 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-02-04 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-02-03 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-01-28 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-01-22 | Jules | No external dependencies. Clean security sweep. | Automated audit with `security_check.py`. |
| 2026-01-21 | Jules | No external dependencies. Clean security sweep. | Verified no secrets or insecure URLs. |
| 2026-01-20 | Jules | No external dependencies. Clean security sweep. | Verified no secrets or insecure URLs. |
| 2026-01-19 | Jules | No external dependencies. Clean security sweep. | Verified no secrets or insecure URLs. |
| 2024-05-21 | Jules | No external dependencies. Clean security sweep. | Updated report. |
| [Previous Date] | [Previous Auditor] | Initial audit. | Created SecurityTests. |

## Dependency Policy

Major version bumps must be flagged for manual review instead of auto-merge.

## Dependency Audit

**Tool(s) used:** `security_check.py`, Manual Inspection
**Target:** Root directory and subdirectories

### Findings

After a comprehensive scan of the repository, **no external dependencies were found**.

- **Node.js (npm/yarn):** No `package.json`, `yarn.lock`, or `package-lock.json` files found.
- **Swift Package Manager:** No `Package.swift` or `Package.resolved` files found. No remote packages referenced in `PixelPet.xcodeproj`.
- **CocoaPods:** No `Podfile` or `Podfile.lock` files found.
- **Carthage:** No `Cartfile` or `Cartfile.resolved` files found.
- **Python:** `performance_budget.py` uses only Python standard library modules (`os`, `sys`, `time`, `urllib.request`, `argparse`). No `requirements.txt` or `Pipfile`.

**Conclusion:** There are no external libraries to audit or patch. The project relies entirely on first-party code and standard iOS/Swift SDKs. `npm audit` and `yarn audit` are not applicable.

## Security Sweep

**Tool(s) used:** `security_check.py`, Manual Code Review, Static Analysis

### Findings

1.  **Secrets & Credentials:**
    - Scanned for keywords (`API_KEY`, `SECRET`, `PASSWORD`, `TOKEN`).
    - **Result:** No hardcoded secrets found.

2.  **Network Security:**
    - Scanned for insecure HTTP usage (`http://`).
    - **Result:**
        - `LLMConfig.baseURL` is set to `http://localhost:8000/v1` (Acceptable for local development).
        - `PixelPetTests/LLMServiceTests.swift` uses `http://test.com` for mocking (Acceptable for tests).
        - SVG assets contain `xmlns="http://www.w3.org/2000/svg"` (Standard XML namespace).
        - No other insecure remote URLs found in source code.
        - `PixelPetTests/SecurityTests.swift` enforces that `LLMConfig.baseURL` must be either `localhost` or `https://`.

3.  **Data Persistence:**
    - Reviewed `PersistenceManager.swift`.
    - **Result:** Uses `UserDefaults` for `GameState`. No sensitive user data (PII/Passwords) appears to be stored.

4.  **Major Version Bumps:**
    - Not applicable as there are no dependencies.

5.  **Test Enforcement:**
    - **Finding:** The entire `PixelPetTests` target appears to be **missing** from `PixelPet.xcodeproj`. All test files in `PixelPetTests/` are unlinked and not part of the build.
    - **Implication:** No unit tests (including security tests) are running during standard test execution or CI.
    - **Recommendation:** Re-create the `PixelPetTests` target in Xcode and add all files from `PixelPetTests/` to it.

### Actions Taken

- Enabled CI security checks in `.github/workflows/swift.yml`.
- Created `security_check.py` to automate dependency and security audits.
- Verified codebase is clean of common low-hanging security fruits.
- Confirmed strict transport security tests are in place.
- **Restored `PixelPetTests` Target:** Injected a missing test target into `project.pbxproj` and linked all 32 unit tests (including `SecurityTests`). This ensures that future audits and CI runs will actually execute the test suite.
