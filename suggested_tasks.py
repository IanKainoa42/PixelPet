import os
import sys

def scan_files(root_dir):
    extensions = {'.swift', '.py', '.md'}
    keywords = ['TODO', 'FIXME', 'PERF']
    ignore_dirs = {'.git', '.build', 'build', 'dist', '.xcodeproj'}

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
                                        found_tasks.append({
                                            'file': filepath,
                                            'line': line_num,
                                            'keyword': keyword,
                                            'content': line.strip()
                                        })
                except Exception as e:
                    print(f"Error reading {filepath}: {e}")

    return found_tasks

def main():
    root_dir = "."
    tasks = scan_files(root_dir)

    if not tasks:
        print("No tasks found! 🎉")
        sys.exit(0)

    print(f"Found {len(tasks)} suggested tasks:\n")
    for task in tasks:
        print(f"[{task['keyword']}] {task['file']}:{task['line']}")
        print(f"  {task['content']}")
        print("-" * 40)

if __name__ == "__main__":
    main()
