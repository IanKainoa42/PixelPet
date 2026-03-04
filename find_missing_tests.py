import os

source_files = []
test_files = set()

for dirpath, dirnames, filenames in os.walk('./PixelPet'):
    for filename in filenames:
        if filename.endswith('.swift') and not filename.endswith('Tests.swift'):
            source_files.append(os.path.join(dirpath, filename))

for dirpath, dirnames, filenames in os.walk('./PixelPetTests'):
    for filename in filenames:
        if filename.endswith('Tests.swift'):
            test_files.add(filename)

missing = []
for filepath in source_files:
    filename = os.path.basename(filepath)
    test_filename = filename.replace('.swift', 'Tests.swift')
    if test_filename not in test_files:
        missing.append(filepath)

print("\n".join(missing))
