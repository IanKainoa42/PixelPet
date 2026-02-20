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

def main():
    root_dir = "."
    tasks = scan_files(root_dir)

    if not tasks:
        print("No tasks found! 🎉")
        sys.exit(0)

    print(f"Found {len(tasks)} suggested tasks:\n")
    for task in tasks:
        priority_marker = " 🔥" if task['score'] > 0 else ""
        print(f"[{task['keyword']}] {task['file']}:{task['line']}{priority_marker}")
        print(f"  {task['content']}")
        print("-" * 40)

if __name__ == "__main__":
    main()
