"""Check the deployed main Chinese translator's user-dictionary setting."""
from pathlib import Path
import sys
import yaml

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / "Library/Rime"
config = yaml.safe_load((root / "build/wanxiang_pro.schema.yaml").read_text())
assert config["translator"]["enable_user_dict"] is True, "Main Chinese learning is disabled"
assert config["user_dict_set"]["enable_user_dict"] is True
assert config["add_user_dict"]["enable_user_dict"] is True
print("PASS: main Chinese user dictionary enabled; existing personal learning remains enabled")
