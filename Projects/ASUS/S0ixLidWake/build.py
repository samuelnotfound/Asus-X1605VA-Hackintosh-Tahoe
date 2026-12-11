"""Build an opt-in lid-wake experiment; never install it or change an EFI."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parent
config = json.loads((root / 'Upstream.json').read_text())
patch = root / config['patch']
output = root / 'build'
output.mkdir(exist_ok=True)


def run(*args, cwd=None, capture=False):
    return subprocess.run(args, cwd=cwd, check=True, text=True,
                          stdout=subprocess.PIPE if capture else None).stdout


with tempfile.TemporaryDirectory(prefix='asus-lid-build-') as directory:
    temp = Path(directory)
    source, sdk = temp / 'driver', temp / 'MacKernelSDK'
    for target, repository, commit in [
        (source, config['repository'], config['commit']),
        (sdk, config['sdk_repository'], config['sdk_commit']),
    ]:
        run('git', 'clone', '--no-checkout', repository, str(target))
        run('git', 'checkout', '--detach', commit, cwd=target)
    assert (source / 'VERSION').read_text().strip() == config['version']
    run('git', 'apply', '--check', str(patch), cwd=source)
    run('git', 'apply', str(patch), cwd=source)
    test = temp / 'asus-lid-test'
    run('xcrun', 'clang++', '-std=c++17', '-O2', '-Wall', '-Wextra', '-Werror',
        '-I' + str(source / 'S0ixStandby'), str(root / 'tests/asus-lid.cpp'), '-o', str(test))
    run(str(test))

    for configuration, options in [('Release', []), ('Debug', ['DEBUG=1'])]:
        run('make', 'SDK=' + str(sdk), *options, cwd=source)
        kext = source / 'build' / configuration / 'S0ixStandby.kext'
        binary = kext / 'Contents/MacOS/S0ixStandby'
        header = run('otool', '-hv', str(binary), capture=True)
        assert 'X86_64' in header and 'KEXTBUNDLE' in header, header
        imports = run('nm', '-u', str(binary), capture=True)
        for forbidden in ['___cxa_atexit', '___dso_handle', '_atexit', 'chkstk_darwin', 'DispatchE5IORPC']:
            assert forbidden not in imports, forbidden
        run('plutil', '-lint', str(kext / 'Contents/Info.plist'))
        resources = kext / 'Contents/Resources'
        resources.mkdir(exist_ok=True)
        shutil.copyfile(source / 'LICENSE', resources / 'LICENSE-S0ixStandby.txt')
        shutil.copyfile(root / 'README.md', resources / 'LID-WAKE-EXPERIMENT.md')
        (resources / 'ASUS-LID-BUILD.json').write_text(json.dumps({
            **config, 'configuration': configuration,
            'patch_sha256': hashlib.sha256(patch.read_bytes()).hexdigest(),
            'hardware_tested': False, 'opt_in_only': True,
        }, indent=2) + '\n')
        run('codesign', '--force', '--sign', '-', str(kext))
        run('codesign', '--verify', '--strict', str(kext))
        archive = output / ('S0ixStandby-X1605VA-Lid-Test-' + configuration + '.zip')
        run('ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', str(kext), str(archive))
        print('Built test artifact:', archive, flush=True)
print('No EFI changed; no kext loaded; physical lid behavior remains unverified.')
