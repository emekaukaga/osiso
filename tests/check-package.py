#!/usr/bin/env python3
"""Portable package smoke test: validates paths, resources and shell syntax.
Does not compile the macOS app or touch installed data.
"""
from pathlib import Path
import plistlib
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
def run(*args, cwd=None):
    subprocess.run([str(v) for v in args], cwd=cwd, check=True)

for p in root.rglob('*'):
    if p.suffix in ('.sh', '.command') or p.name == 'Quick Action Script.txt':
        run('bash', '-n', p)

with tempfile.TemporaryDirectory(prefix='osiso test ') as tmp:
    tmp = Path(tmp)
    run('bash', root/'Install ọsịsọ.command', '--check', cwd=tmp)
    run('bash', root/'Install Read in ọsịsọ Quick Action.command', '--check', cwd=tmp)
    bundle = tmp/'New build ọsịsọ.app'
    run('bash', root/'scripts/stage-resources.sh', bundle, cwd=tmp)
    for original, staged in {
        'src/Info.plist':'Contents/Info.plist',
        'src/index.html':'Contents/Resources/index.html',
        'assets/AppIcon.png':'Contents/Resources/AppIcon.png',
        'assets/AppIcon.icns':'Contents/Resources/AppIcon.icns',
        'scripts/Quick Action Script.txt':'Contents/Resources/Quick Action Script.txt',
        'docs/INSTALLATION.md':'Contents/Resources/~README.txt',
        'docs/DOCUMENTATION.md':'Contents/Resources/~DOCUMENTATION.md',
        'CHANGELOG.md':'Contents/Resources/~CHANGELOG.md',
    }.items():
        assert (root/original).read_bytes() == (bundle/staged).read_bytes(), original
    with (bundle/'Contents/Info.plist').open('rb') as f:
        p = plistlib.load(f)
    assert p['CFBundleIdentifier'] == 'com.speedreader.desktop'
    assert p['CFBundleShortVersionString'] == '0.2.4'
    assert p['CFBundleExecutable'] == 'SpeedReader'
    assert p['CFBundleIconFile'] == 'AppIcon'
    assert p['NSHumanReadableCopyright'] == '© 2026 CKU. All rights reserved.'
    for name in ('Info.plist', 'document.wflow'):
        with (root/'workflows/Read in ọsịsọ.workflow/Contents'/name).open('rb') as f:
            plistlib.load(f)

print('PASS: shell syntax, portable install preflight, app resource staging, plist metadata, workflow paths.')
