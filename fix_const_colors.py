import os

replacements = {
    'Colors.grey[800]!': 'const Color(0xFF424242)',
    'Colors.grey[600]!': 'const Color(0xFF757575)',
    'Colors.grey[400]!': 'const Color(0xFFBDBDBD)',
    'Colors.grey[300]!': 'const Color(0xFFE0E0E0)',
    # Handle cases where const is already before it, to avoid `const const Color`
    'const const Color': 'const Color'
}

count = 0
for root, dirs, files in os.walk('c:/Projects/DanceConnect/mobile_app/lib'):
    for file in files:
        if file.endswith('.dart'):
            path = os.path.join(root, file)
            with open(path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            new_content = content
            for old, new in replacements.items():
                new_content = new_content.replace(old, new)
                
            # Clean up double const
            new_content = new_content.replace('const const Color', 'const Color')
            
            if new_content != content:
                with open(path, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                count += 1
print(f'Total files updated with hex colors: {count}')
