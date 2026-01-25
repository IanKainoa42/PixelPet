#!/usr/bin/env python3
import os
import sys
import re

def main():
    print("Starting security sweep...")

    root_dir = "."
    # Keywords to flag as potential secrets
    secret_keywords = ["API_KEY", "SECRET", "PASSWORD", "CREDENTIAL"]
    # "TOKEN" is too generic and often used in code (e.g. tokenizer), but I'll include it and allowlist if needed.
    # Actually, let's keep it and see. The grep didn't show many hits for TOKEN in code, just the report.
    secret_keywords.append("TOKEN")

    # Directories to ignore
    ignore_dirs = {
        '.git', '.github', '.vscode', '.build', 'build', 'dist',
        'PixelPet.xcodeproj', 'PixelPet.app'
    }

    # Files to completely ignore (e.g., reports, this script)
    ignore_files = {
        'DEPENDENCY_REPORT.md',
        'security_check.py',
        'suggested_tasks.py',
        '.DS_Store'
    }

    # Specific allowlist for insecure URLs (file path -> allowed patterns)
    url_allowlist = {
        'PixelPet/Utilities/Constants.swift': [r'http://localhost'],
        'PixelPetTests/LLMServiceTests.swift': [r'http://test\.com'],
        'performance_budget.py': [r'http://localhost'],
        'PixelPetTests/SecurityTests.swift': [r'http://', r'https://'],
    }

    # Specific allowlist for secrets (file path -> allowed keywords)
    secret_allowlist = {
        'DEPENDENCY_REPORT.md': secret_keywords, # It lists them
        'security_check.py': secret_keywords,     # It lists them
    }

    issues_found = False

    for dirpath, dirnames, filenames in os.walk(root_dir):
        # Filter directories
        dirnames[:] = [d for d in dirnames if d not in ignore_dirs]

        for filename in filenames:
            if filename in ignore_files:
                continue

            filepath = os.path.join(dirpath, filename)
            rel_path = os.path.relpath(filepath, root_dir)

            # Skip image files / zips regarding code scan, but we might want to scan SVGs for URLs
            ext = os.path.splitext(filename)[1].lower()
            if ext in ['.zip', '.png', '.jpg', '.jpeg', '.xcassets', '.appiconset', '.imageset']:
                continue

            try:
                with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                    content = f.read()
                    lines = content.splitlines()

                    # 1. Check for Secrets
                    for keyword in secret_keywords:
                        # Skip if this file is allowed to have this keyword
                        if rel_path in secret_allowlist and keyword in secret_allowlist[rel_path]:
                            continue

                        if keyword in content:
                            # Verify line by line for context
                            for i, line in enumerate(lines, 1):
                                if keyword in line:
                                    print(f"[SECRET] Potential {keyword} found in {rel_path}:{i}")
                                    print(f"  Line: {line.strip()}")
                                    issues_found = True

                    # 2. Check for Insecure URLs (http://)
                    if 'http://' in content:
                        # Skip SVGs standard namespace
                        if ext == '.svg' and 'http://www.w3.org/2000/svg' in content:
                            # If that's the only http, skip.
                            # But simply splitting lines is safer.
                            pass

                        for i, line in enumerate(lines, 1):
                            if 'http://' in line:
                                # Check allowlist
                                allowed = False

                                # SVG Exception
                                if ext == '.svg' and 'http://www.w3.org/2000/svg' in line:
                                    allowed = True

                                # Explicit file allowlist
                                if not allowed and rel_path in url_allowlist:
                                    for pattern in url_allowlist[rel_path]:
                                        if re.search(pattern, line):
                                            allowed = True
                                            break

                                if not allowed:
                                    print(f"[INSECURE URL] Found http:// in {rel_path}:{i}")
                                    print(f"  Line: {line.strip()}")
                                    issues_found = True

            except Exception as e:
                print(f"Error reading {rel_path}: {e}")

    if issues_found:
        print("\nSecurity sweep FAILED. Issues found.")
        sys.exit(1)
    else:
        print("\nSecurity sweep PASSED. No issues found.")
        sys.exit(0)

if __name__ == "__main__":
    main()
