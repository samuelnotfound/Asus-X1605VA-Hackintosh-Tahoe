"""Run the native menu test with a deadline and a stack sample on a stall."""
import os
from pathlib import Path
import signal
import subprocess
import sys

print('Running native menu test (180-second deadline)', flush=True)
process = subprocess.Popen(['build/tests/menu-test'], start_new_session=True)
try:
    result = process.wait(timeout=180)
except subprocess.TimeoutExpired:
    print('Native menu test stalled; sampling before terminating it.', flush=True)
    try:
        subprocess.run(['/usr/bin/sample', str(process.pid), '1', '1', '-file',
                        'build/tests/menu-test-stall.txt'], timeout=15, check=False)
        sample = Path('build/tests/menu-test-stall.txt')
        if sample.exists():
            print(sample.read_text().split('Binary Images:', 1)[0], flush=True)
    finally:
        os.killpg(process.pid, signal.SIGKILL)
        process.wait()
    sys.exit(124)
sys.exit(result if result >= 0 else 128 - result)
