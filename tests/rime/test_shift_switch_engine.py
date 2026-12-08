"""Run only against an isolated Rime user-data directory."""
from pathlib import Path
import subprocess
import sys

root, probe = map(Path, sys.argv[1:3])
sequences = [
    "{Shift_L}{Release+Shift_L}",
    "{Shift_R}{Release+Shift_R}",
    "{Shift_L}{Shift+A}{Release+Shift_L}",
    "ni{Shift_L}{Release+Shift_L}",
]
result = subprocess.run([str(probe), str(root), "wanxiang_pro", *sequences], capture_output=True, text=True, check=True)
cases = {part.partition("\n")[0]: part.partition("\n")[2] for part in result.stdout.split("CASE\t")[1:]}
for sequence in sequences:
    assert "ASCII\t0\n" in cases[sequence], (sequence, cases[sequence])
    assert "COMMIT\t" not in cases[sequence], (sequence, cases[sequence])
assert "CAND\t1\tA\n" in cases[sequences[2]], cases[sequences[2]]
assert "PREEDIT\tni\n" in cases[sequences[3]], cases[sequences[3]]
assert "error" not in result.stderr.lower(), result.stderr
print("PASS: left/right Shift do not switch modes or commit input; Shift+A still produces A")
