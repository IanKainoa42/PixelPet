import os
import re
import sys

def find_tasks(root_dir):
    # Regex patterns for different comment styles
    # We construct the regex parts separately to avoid self-detection
    todo_kw = "TODO"
    fixme_kw = "FIXME"
    perf_kw = "PERF"

    # Matches // TODO, # TODO, etc.
    # Group 1: Comment start (// or #)
    # Group 2: Keyword
    pattern_str = r'(//|#)\s*(' + f"{todo_kw}|{fixme_kw}|{perf_kw}" + r')'
    main_pattern = re.compile(pattern_str, re.IGNORECASE)

    tasks = []

    # Extensions to scan
    valid_extensions = {'.swift', '.py', '.md'}

    # Directories to exclude
    exclude_dirs = {'.git', '.vscode', '.build', 'build', 'DerivedData', '__pycache__'}

    print(f"Scanning for tasks in {root_dir}...")

    for dirpath, dirnames, filenames in os.walk(root_dir):
        # Modify dirnames in-place to skip excluded directories
        dirnames[:] = [d for d in dirnames if d not in exclude_dirs]

        for filename in filenames:
            ext = os.path.splitext(filename)[1]
            if ext not in valid_extensions:
                continue

            filepath = os.path.join(dirpath, filename)

            # Skip this script itself to avoid false positives from the regex construction above
            # (though the split construction helps, scanning the file itself is unnecessary)
            if os.path.abspath(filepath) == os.path.abspath(__file__):
                continue

            try:
                with open(filepath, 'r', encoding='utf-8') as f:
                    lines = f.readlines()
                    for i, line in enumerate(lines):
                        match = main_pattern.search(line)
                        if match:
                            tag = match.group(2).upper() # Normalize tag to uppercase
                            tasks.append({
                                'file': filepath,
                                'line': i + 1,
                                'tag': tag,
                                'content': line.strip()
                            })
            except Exception as e:
                print(f"Could not read file {filepath}: {e}")

    return tasks

def print_report(tasks):
    if not tasks:
        print("\n🎉 No pending tasks found! The backlog is clean.")
        return

    print(f"\nFound {len(tasks)} pending tasks:\n")

    # Group by tag for better visibility
    by_tag = {'PERF': [], 'FIXME': [], 'TODO': []}
    for task in tasks:
        # Use uppercase tag for grouping
        tag_upper = task['tag'].upper()
        if tag_upper in by_tag:
            by_tag[tag_upper].append(task)
        else:
            if tag_upper not in by_tag: by_tag[tag_upper] = []
            by_tag[tag_upper].append(task)

    # Print PERF first as requested (priority)
    for tag in ['PERF', 'FIXME', 'TODO']:
        items = by_tag.get(tag, [])
        if items:
            print(f"--- {tag} ({len(items)}) ---")
            for item in items:
                print(f"{item['file']}:{item['line']}")
                print(f"  {item['content']}")
            print("")

def main():
    root_dir = "."
    tasks = find_tasks(root_dir)
    print_report(tasks)

    # Exit with success code regardless of findings, as this is a reporting tool
    sys.exit(0)

if __name__ == "__main__":
    main()
