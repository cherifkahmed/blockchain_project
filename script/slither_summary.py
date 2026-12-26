#!/usr/bin/env python3
"""Resume les sorties JSON de Slither (reports/json/*.json) en tableau Markdown."""
import glob
import json
import os

rows = []
for path in sorted(glob.glob("reports/json/*.json")):
    name = os.path.basename(path)[:-5]  # ex : vulnerable_BountyPayout
    with open(path) as f:
        data = json.load(f)

    if not data.get("success", True):
        rows.append((name, "ERREUR D'ANALYSE", "-", "-", str(data.get("error"))[:90]))
        continue

    detectors = data.get("results", {}).get("detectors", [])
    if not detectors:
        rows.append((name, "(aucun finding)", "-", "-", "-"))
    for d in detectors:
        first_line = d.get("description", "").strip().split("\n")[0]
        rows.append((name, d["check"], d["impact"], d["confidence"], first_line[:90]))

lines = ["| Contrat | Detecteur | Impact | Confiance | Description |", "|---|---|---|---|---|"]
for r in rows:
    lines.append("| " + " | ".join(x.replace("|", "/") for x in r) + " |")

out = "\n".join(lines)
print(out)
with open("reports/slither_summary.md", "w") as f:
    f.write(out + "\n")