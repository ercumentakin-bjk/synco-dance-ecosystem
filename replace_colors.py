import os, re

color_map = {
    r'Colors\.green(\.withOpacity\([^\)]*\))?': r'Colors.grey[400]',
    r'Colors\.green\.shade\d+': r'Colors.grey[800]',
    r'Colors\.greenAccent(\.shade\d+)?': r'Colors.grey[400]',
    r'Colors\.purple(\.withOpacity\([^\)]*\))?': r'Colors.grey[800]',
    r'Colors\.deepPurpleAccent(\.withValues\([^\)]*\))?': r'Colors.grey[300]'
}

def replace_colors(content):
    content = re.sub(r'Colors\.green\.withOpacity\(([^)]+)\)', r'Colors.grey[400]!.withOpacity(\1)', content)
    content = re.sub(r'Colors\.green\.shade\d+', 'Colors.grey[800]!', content)
    content = re.sub(r'Colors\.green(?![A-Za-z])', 'Colors.grey[400]!', content)
    
    content = re.sub(r'Colors\.greenAccent\.shade\d+', 'Colors.grey[300]!', content)
    content = re.sub(r'Colors\.greenAccent(?![A-Za-z])', 'Colors.grey[300]!', content)
    
    content = re.sub(r'Colors\.purple\.withOpacity\(([^)]+)\)', r'Colors.grey[800]!.withOpacity(\1)', content)
    content = re.sub(r'Colors\.purple(?![A-Za-z])', 'Colors.grey[800]!', content)
    
    content = re.sub(r'Colors\.deepPurpleAccent\.withValues\(alpha:\s*([^)]+)\)', r'Colors.grey[300]!.withOpacity(\1)', content)
    content = re.sub(r'Colors\.deepPurpleAccent(?![A-Za-z])', 'Colors.grey[300]!', content)
    
    # Custom matches for specific known lines using different formats
    content = content.replace('Colors.teal', 'Colors.grey[600]!') # Found in admin_dashboard_screen.dart
    
    return content

count = 0
for root, dirs, files in os.walk('c:/Projects/DanceConnect/mobile_app/lib'):
    for file in files:
        if file.endswith('.dart'):
            path = os.path.join(root, file)
            with open(path, 'r', encoding='utf-8') as f:
                content = f.read()
            new_content = replace_colors(content)
            if new_content != content:
                with open(path, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                print(f'Updated {path}')
                count += 1
print(f'Total files updated: {count}')
