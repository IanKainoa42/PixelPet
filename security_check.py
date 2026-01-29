import os
import sys

def check_dependencies(root_dir):
    print("Checking for dependencies...")
    forbidden_files = ['package.json', 'yarn.lock', 'Podfile', 'Cartfile', 'Package.swift', 'requirements.txt']
    found_issues = []

    # Check for forbidden files
    for root, dirs, files in os.walk(root_dir):
        if '.git' in dirs: dirs.remove('.git')
        if 'Assets.xcassets' in dirs: dirs.remove('Assets.xcassets')

        for file in files:
            if file in forbidden_files:
                found_issues.append(f"Found forbidden dependency file: {os.path.join(root, file)}")

    # Check Xcode project for Swift Packages
    pbxproj_path = os.path.join(root_dir, 'PixelPet.xcodeproj', 'project.pbxproj')
    if os.path.exists(pbxproj_path):
        try:
            with open(pbxproj_path, 'r', encoding='utf-8', errors='ignore') as f:
                content = f.read()
                if 'XCRemoteSwiftPackageReference' in content:
                    found_issues.append(f"Found Swift Package reference in {pbxproj_path}")
        except Exception as e:
            found_issues.append(f"Could not read project file: {e}")

    return found_issues

def check_secrets(root_dir):
    print("Checking for secrets...")
    keywords = ['API_KEY', 'SECRET', 'PASSWORD', 'TOKEN']
    # Files to explicitly ignore
    ignore_files = ['security_check.py', 'DEPENDENCY_REPORT.md', 'SECURITY.md']
    # Directories to ignore
    ignore_dirs = {'.git', 'Assets.xcassets', 'streamline-pixel---free--32x32-SVG', 'streamline-pixel---free--32x32-SVG v2'}

    found_issues = []

    for root, dirs, files in os.walk(root_dir):
        # Filter directories
        dirs[:] = [d for d in dirs if d not in ignore_dirs and not d.endswith('.zip')]

        for file in files:
            if file in ignore_files or file.endswith('.zip') or file.endswith('.DS_Store'):
                continue

            filepath = os.path.join(root, file)
            try:
                with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                    for i, line in enumerate(f, 1):
                        for keyword in keywords:
                            if keyword in line:
                                # Simple heuristic: if it looks like an assignment or value
                                # This is a very basic check.
                                found_issues.append(f"Potential secret '{keyword}' in {filepath}:{i}")
            except Exception as e:
                # Binary files or others might fail
                pass

    return found_issues

def check_unlinked_tests(root_dir):
    print("Checking for unlinked tests...")
    found_issues = []
    tests_dir = os.path.join(root_dir, 'PixelPetTests')
    pbxproj_path = os.path.join(root_dir, 'PixelPet.xcodeproj', 'project.pbxproj')

    if not os.path.exists(tests_dir):
        return []

    if not os.path.exists(pbxproj_path):
        return [f"Project file not found: {pbxproj_path}"]

    try:
        with open(pbxproj_path, 'r', encoding='utf-8', errors='ignore') as f:
            project_content = f.read()
    except Exception as e:
        return [f"Could not read project file: {e}"]

    for root, _, files in os.walk(tests_dir):
        for file in files:
            if file.endswith('.swift'):
                # Check if file is in project
                # We check for the filename presence. This is a heuristic.
                if file not in project_content:
                    found_issues.append(f"Test file not linked in project: {os.path.join(root, file)}")

    return found_issues

def check_insecure_urls(root_dir):
    print("Checking for insecure URLs...")
    found_issues = []
    ignore_dirs = {'.git', 'Assets.xcassets', 'streamline-pixel---free--32x32-SVG', 'streamline-pixel---free--32x32-SVG v2'}
    ignore_files = ['security_check.py', 'DEPENDENCY_REPORT.md', 'SECURITY.md']

    allowed_hosts = ['localhost', '127.0.0.1', 'test.com']

    for root, dirs, files in os.walk(root_dir):
        dirs[:] = [d for d in dirs if d not in ignore_dirs and not d.endswith('.zip')]

        for file in files:
            if file in ignore_files or file.endswith('.zip') or file.endswith('.DS_Store'):
                continue

            filepath = os.path.join(root, file)
            try:
                with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                    for i, line in enumerate(f, 1):
                        if 'http://' in line:
                            # Check if it's allowed
                            is_allowed = False
                            for host in allowed_hosts:
                                if f"http://{host}" in line:
                                    is_allowed = True
                                    break

                            # Allow checks for http:// string literals (e.g. in tests)
                            if 'hasPrefix("http://")' in line or 'hasPrefix("https://")' in line:
                                is_allowed = True

                            if not is_allowed:
                                found_issues.append(f"Insecure URL 'http://' in {filepath}:{i} -> {line.strip()}")
            except Exception as e:
                pass

    return found_issues

def main():
    root_dir = "."
    all_issues = []

    all_issues.extend(check_dependencies(root_dir))
    all_issues.extend(check_secrets(root_dir))
    all_issues.extend(check_insecure_urls(root_dir))
    all_issues.extend(check_unlinked_tests(root_dir))

    if all_issues:
        print("\n❌ Security/Dependency Issues Found:")
        for issue in all_issues:
            print(f"  - {issue}")
        sys.exit(1)
    else:
        print("\n✅ No issues found. Clean sweep!")
        sys.exit(0)

if __name__ == "__main__":
    main()
