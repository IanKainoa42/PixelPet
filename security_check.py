import os
import sys

def check_dependencies(root_dir):
    print("Checking for dependencies...")
    forbidden_files = [
        'package.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb',
        'Podfile', 'Cartfile',
        'requirements.txt', 'Pipfile', 'Pipfile.lock', 'pyproject.toml',
        'Gemfile', 'Gemfile.lock', 'go.mod', 'go.sum', 'Cargo.toml', 'Cargo.lock'
    ]
    found_issues = []

    # Check for forbidden files
    for root, dirs, files in os.walk(root_dir):
        if '.git' in dirs: dirs.remove('.git')
        if 'Assets.xcassets' in dirs: dirs.remove('Assets.xcassets')

        for file in files:
            if file in forbidden_files:
                found_issues.append(f"Found forbidden dependency file: {os.path.join(root, file)}")
            elif file == 'Package.swift':
                # Allow Package.swift only if it has no external dependencies
                filepath = os.path.join(root, file)
                try:
                    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                        content = f.read()
                        if '.package(url:' in content or 'dependencies: [' in content:
                            # Check if dependencies are empty or local
                            # Simple heuristic: if 'url:' is present, it's external
                            if 'url:' in content:
                                found_issues.append(f"Found Package.swift with external dependencies: {filepath}")
                except Exception as e:
                    found_issues.append(f"Could not read Package.swift: {e}")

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

                            # Ignore comments
                            if line.strip().startswith('//'):
                                is_allowed = True

                            # Ignore URLs inside comments (simple check: // comes before http://)
                            if '//' in line:
                                comment_index = line.find('//')
                                url_index = line.find('http://')
                                if comment_index != -1 and comment_index < url_index:
                                    is_allowed = True

                            # Ignore test assertions
                            if 'XCTAssert' in line or 'expect(' in line:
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
