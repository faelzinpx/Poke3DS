# Blender background build of just the two orchard models and their fruit.
from pathlib import Path
src=Path(__file__).with_name("marcos.py").read_text(encoding="utf-8-sig")
exec(src[:src.index("def tower(")]+src[src.index("for version in range(2):",src.index('save("Estandarte")')):src.index("# Field station")])
