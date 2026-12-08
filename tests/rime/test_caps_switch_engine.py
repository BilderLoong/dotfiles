"""Run only against an isolated Rime user-data directory."""
from pathlib import Path
import subprocess
import sys

root, probe = map(Path, sys.argv[1:3])
sequences = [
    "{Caps_Lock}{Release+Caps_Lock}",
    "ni{Caps_Lock}{Release+Caps_Lock}",
    "{Shift_L}{Shift+A}{Release+Shift_L}",
]
result = subprocess.run([str(probe), str(root), "wanxiang_pro", *sequences], capture_output=True, text=True, check=True)
cases = {part.partition("\n")[0]: part.partition("\n")[2] for part in result.stdout.split("CASE\t")[1:]}
for sequence in sequences:
    assert "ASCII\t0\n" in cases[sequence], (sequence, cases[sequence])
    assert "COMMIT\t" not in cases[sequence], (sequence, cases[sequence])
assert "PREEDIT\tni\n" in cases[sequences[1]], cases[sequences[1]]
assert "CAND\t1\tA\n" in cases[sequences[2]], cases[sequences[2]]
assert "error" not in result.stderr.lower(), result.stderr
print("PASS: Caps Lock does not switch Rime modes or clear Chinese input; Shift+A still works")
