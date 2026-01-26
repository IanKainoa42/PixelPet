import os
import sys

def check_security(root_dir):
    secrets = ['API_KEY', 'PASSWORD', 'SECRET']

    insecure_url_marker = 'http://'

    ignore_dirs = {'.git', '.build', 'build', 'dist', '.xcodeproj', 'Assets.xcassets'}

    allowlist_secrets = {
        'DEPENDENCY_REPORT.md',
        'security_check.py'
    }

    allowlist_http = {
        'DEPENDENCY_REPORT.md',
        'PixelPetTests/SecurityTests.swift',
        'PixelPetTests/LLMServiceTests.swift',
        'PixelPet/Utilities/Constants.swift',
        'performance_budget.py',
        'security_check.py'
    }

    issues = []

    for dirpath, dirnames, filenames in os.walk(root_dir):
        dirnames[:] = [d for d in dirnames if d not in ignore_dirs]

        for filename in filenames:
            filepath = os.path.join(dirpath, filename)

            # Skip binary files/archives/images by extension
            if filename.lower().endswith(('.zip', '.png', '.jpg', '.jpeg', '.svg', '.app', '.dSYM', '.pdf', '.DS_Store')):
                continue

            # Skip self
            if os.path.abspath(filepath) == os.path.abspath(__file__):
                continue

            try:
                with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                    for line_num, line in enumerate(f, 1):
                        # Check for secrets
                        for secret in secrets:
                            if secret in line:
                                # Check allowlist
                                is_allowed_secret = False
                                for allowed in allowlist_secrets:
                                    if filepath.endswith(allowed):
                                        is_allowed_secret = True
                                        break

                                if not is_allowed_secret:
                                    issues.append(f"[SECRET CANDIDATE] {filepath}:{line_num}: {line.strip()}")

                        # Check for insecure http
                        if insecure_url_marker in line:
                            # Check if file is allowlisted
                            # We check if the filepath ends with any of the allowlisted paths
                            is_allowed = False
                            for allowed in allowlist_http:
                                if filepath.endswith(allowed):
                                    is_allowed = True
                                    break

                            if not is_allowed:
                                # Localhost exception
                                if 'localhost' in line or '127.0.0.1' in line:
                                    pass
                                # SVG namespace exception
                                elif 'www.w3.org/2000/svg' in line:
                                    pass
                                else:
                                     issues.append(f"[INSECURE URL] {filepath}:{line_num}: {line.strip()}")

            except Exception as e:
                print(f"Error scanning {filepath}: {e}")

    return issues

if __name__ == "__main__":
    issues = check_security(".")
    if issues:
        print("Security issues found:")
        for issue in issues:
            print(issue)
        sys.exit(1)
    else:
        print("Security check passed. No secrets or insecure URLs found.")
