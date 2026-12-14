from pathlib import Path
import argparse
import os
import stat
import sys

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description='Check or repair write permissions in the PIXELRABBIT project.')
parser.add_argument('--fix', action='store_true', help='Add owner write permission to project files and directories.')
args = parser.parse_args()
blocked = []
checked = 0
for path in [ROOT, *ROOT.rglob('*')]:
    checked += 1
    try:
        mode = path.stat().st_mode
        if args.fix:
            path.chmod(mode | (stat.S_IWUSR | (stat.S_IXUSR if path.is_dir() else 0)))
            mode = path.stat().st_mode
        if not (mode & stat.S_IWUSR) or not os.access(path, os.W_OK):
            blocked.append(str(path.relative_to(ROOT)) if path != ROOT else '.')
    except OSError as exc:
        blocked.append(f'{path}: {exc}')
print(f'Checked {checked} project files/folders.')
if blocked:
    print('NOT WRITABLE:')
    for item in blocked:
        print(f' - {item}')
    sys.exit(1)
print('PASS: all project source files and folders are owner-writable.')
