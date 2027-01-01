import subprocess
import sys
from pathlib import Path

from myapp.hello import hello

ROOT = Path(__file__).resolve().parent.parent


def test_default_greeting():
    assert hello() == "Hello World!"


def test_custom_greeting():
    assert hello("Brad") == "Hello Brad!"


def test_cli_default():
    result = subprocess.run([sys.executable, "myapp/hello.py"], cwd=ROOT, capture_output=True, text=True)
    assert result.returncode == 0
    assert result.stdout.strip() == "Hello World!"


def test_cli_with_name():
    result = subprocess.run(
        [sys.executable, "myapp/hello.py", "--name=Brad"], cwd=ROOT, capture_output=True, text=True
    )
    assert result.returncode == 0
    assert result.stdout.strip() == "Hello Brad!"
