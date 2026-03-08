import os
import sys

def scan_files(root_dir):
    extensions = {'.swift', '.py', '.md'}
    keywords = ['TODO', 'FIXME', 'PERF']
    ignore_dirs = {'.git', '.build', 'build', 'dist', '.xcodeproj'}
    priority_keywords = {'speed', 'memory', 'perf', 'optimize', 'slow', 'leak'}

    found_tasks = []

    for dirpath, dirnames, filenames in os.walk(root_dir):
        # Filter out ignored directories
        # Also ignore .xcodeproj directories which are treated as folders in macOS
        dirnames[:] = [d for d in dirnames if d not in ignore_dirs and not d.endswith('.xcodeproj')]

        for filename in filenames:
            ext = os.path.splitext(filename)[1]
            if ext in extensions:
                filepath = os.path.join(dirpath, filename)
                # Skip this script itself to avoid false positives if I add TODOs here in comments
                if os.path.basename(filepath) == 'suggested_tasks.py':
                    continue

                try:
                    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                        for line_num, line in enumerate(f, 1):
                            for keyword in keywords:
                                if keyword in line:
                                    # Heuristic to check if it looks like a comment
                                    # Swift: //, Python: #, Markdown: <!--
                                    if '//' in line or '#' in line or '<!--' in line:
                                        content = line.strip()
                                        score = 0
                                        # Check for priority keywords
                                        lower_content = content.lower()
                                        for pk in priority_keywords:
                                            if pk in lower_content:
                                                score += 1

                                        # PERF keyword itself is high priority
                                        if keyword == 'PERF':
                                            score += 1

                                        found_tasks.append({
                                            'file': filepath,
                                            'line': line_num,
                                            'keyword': keyword,
                                            'content': content,
                                            'score': score
                                        })
                except Exception as e:
                    print(f"Error reading {filepath}: {e}")

    # Sort tasks by score descending
    found_tasks.sort(key=lambda x: x['score'], reverse=True)
    return found_tasks

def scan_coverage(root_dir):
    """Find 1-2 low-coverage modules prioritizing Views, Models, Services, Data Transforms."""
    import random

    # Priority paths: API handlers, rendering, data transforms
    priority_dirs = ['Views', 'Services', 'Models', 'AI']

    # Gather all source files and test files
    source_files = []
    test_files = set()

    for dirpath, dirnames, filenames in os.walk(os.path.join(root_dir, 'PixelPet')):
        for filename in filenames:
            if filename.endswith('.swift') and not filename.endswith('Tests.swift'):
                source_files.append(os.path.join(dirpath, filename))

    for dirpath, dirnames, filenames in os.walk(os.path.join(root_dir, 'PixelPetTests')):
        for filename in filenames:
            if filename.endswith('Tests.swift'):
                test_files.add(filename)

    # Find files missing tests
    missing_tests = []
    for filepath in source_files:
        filename = os.path.basename(filepath)
        test_filename = filename.replace('.swift', 'Tests.swift')
        if test_filename not in test_files:
            # Calculate priority score
            score = 0
            for pd in priority_dirs:
                if f"/{pd}/" in filepath:
                    score += 10

            # Additional heuristic: View, Service, Manager are good targets
            if "View" in filename or "Service" in filename or "Manager" in filename or "Filter" in filename:
                score += 5

            missing_tests.append({
                'file': filepath,
                'score': score
            })

    # Sort by score (descending) and shuffle within the same score to get variety
    missing_tests.sort(key=lambda x: (x['score'], random.random()), reverse=True)

    tasks = []
    for i, item in enumerate(missing_tests[:2]):
        tasks.append({
            'file': item['file'],
            'line': 1,
            'keyword': 'TEST',
            'content': f"Needs test coverage. High priority for performance/rendering/data paths.",
            'score': item['score']
        })

    return tasks

def main():
    root_dir = "."
    tasks = scan_files(root_dir)
    coverage_tasks = scan_coverage(root_dir)
    tasks.extend(coverage_tasks)

    # Re-sort to put high priority tasks at top
    tasks.sort(key=lambda x: x['score'], reverse=True)

    if not tasks:
        print("No tasks found! 🎉")
        sys.exit(0)

    # When run via Xcode, output should be in this format to show up in Issue Navigator:
    # {filepath}:{line}: warning: {message}
    # We output both the Xcode format and a readable format.
    for task in tasks:
        # Xcode warning format
        # Use full path if we can, otherwise relative is often okay
        abs_path = os.path.abspath(task['file'])

        # We use "warning" so it shows as a yellow warning in Xcode.
        # For FIXME, we could use "error", but warning is safer.
        print(f"{abs_path}:{task['line']}: warning: [{task['keyword']}] {task['content']}")

    print(f"\nFound {len(tasks)} suggested tasks:\n")
    for task in tasks:
        priority_marker = " 🔥" if task['score'] > 0 else ""
        print(f"[{task['keyword']}] {task['file']}:{task['line']}{priority_marker}")
        print(f"  {task['content']}")
        print("-" * 40)

if __name__ == "__main__":
    main()
