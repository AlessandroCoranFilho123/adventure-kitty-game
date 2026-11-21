# -*- coding: utf-8 -*-
"""GLM SESSÃO B — 1B.1 inventário + 1B.6 sonda de colisores (normalizada).
Somente leitura."""
import glob
import io
import os
from collections import Counter

ROOT = "."
cats = Counter()
sizes = Counter()
for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = [d for d in dirnames if d not in (".git", ".godot", "build")]
    for f in filenames:
        p = os.path.join(dirpath, f).replace("\\", "/")
        ext = os.path.splitext(f)[1].lower()
        cats[ext] += 1
        sizes[ext] += os.path.getsize(p)

print("=== 1B.1 INVENTARIO POR EXTENSAO ===")
for ext, n in cats.most_common(20):
    print(f"  {ext or '(sem ext)'}: {n} arquivos, {sizes[ext]/1048576:.1f} MB")

print("=== 1B.6 CENAS: corpo/colisor ===")
for f in glob.glob("scenes/**/*.tscn", recursive=True):
    t = io.open(f, encoding="utf-8", errors="ignore").read()
    print(f"  {f}: StaticBody={t.count('StaticBody3D')} "
          f"ColShape={t.count('CollisionShape3D')}")

print("=== 1B.6.1 STATICBODY3D SEM COLISOR (paths com raiz resolvida) ===")
empty_total = 0
for f in glob.glob("scenes/**/*.tscn", recursive=True):
    lines = io.open(f, encoding="utf-8", errors="ignore").read().splitlines()
    root_name = None
    bodies = set()
    shape_parents = set()
    current_path = ""
    for line in lines:
        s = line.strip()
        if s.startswith("[node "):
            name = s.split('name="')[1].split('"')[0] if 'name="' in s else "?"
            parent = s.split('parent="')[1].split('"')[0] if 'parent="' in s else None
            if parent is None or parent == "":
                current_path = name
                root_name = name
            elif parent == ".":
                current_path = root_name + "/" + name
            else:
                current_path = root_name + "/" + parent + "/" + name
            if 'type="StaticBody3D"' in s:
                bodies.add(current_path)
        elif s.startswith("shape =") and current_path:
            shape_parents.add(current_path)
    for path in sorted(bodies):
        has = any(sp == path or sp.startswith(path + "/") for sp in shape_parents)
        if not has:
            print(f"  {os.path.basename(f)}: '{path}' sem colisor")
            empty_total += 1
print(f"  total sem colisor: {empty_total}")
