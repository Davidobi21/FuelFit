#!/usr/bin/env python3
"""
Fix const keywords before responsive helper methods.
The responsive methods return runtime values, so they can't be const.
"""

import re
import os
import sys

def fix_const_responsive(content):
    """Remove const keyword before context.responsive method calls"""
    
    # Pattern to match: const context.responsive.METHOD_NAME
    # Replace with: context.responsive.METHOD_NAME
    patterns = [
        (r'const\s+context\.responsive\.heightBox', 'context.responsive.heightBox'),
        (r'const\s+context\.responsive\.widthBox', 'context.responsive.widthBox'),
        (r'const\s+context\.responsive\.paddingAll', 'context.responsive.paddingAll'),
        (r'const\s+context\.responsive\.paddingSymmetric', 'context.responsive.paddingSymmetric'),
        (r'const\s+context\.responsive\.paddingOnly', 'context.responsive.paddingOnly'),
        (r'const\s+context\.responsive\.paddingLTRB', 'context.responsive.paddingLTRB'),
    ]
    
    for pattern, replacement in patterns:
        content = re.sub(pattern, replacement, content)
    
    return content

def process_file(filepath):
    """Process a single file"""
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        content = fix_const_responsive(content)
        
        if content != original_content:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"Fixed: {filepath}")
            return True
        else:
            return False
    except Exception as e:
        print(f"Error processing {filepath}: {e}")
        return False

def process_directory(directory):
    """Process all .dart files in a directory recursively"""
    fixed_count = 0
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                if process_file(filepath):
                    fixed_count += 1
    return fixed_count

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: python fix_const_responsive.py <file_or_directory>")
        sys.exit(1)
    
    path = sys.argv[1]
    
    if os.path.isfile(path):
        if process_file(path):
            print(f"\nFixed 1 file")
        else:
            print(f"\nNo changes needed")
    elif os.path.isdir(path):
        count = process_directory(path)
        print(f"\nFixed {count} files")
    else:
        print(f"Error: {path} is not a valid file or directory")
        sys.exit(1)
