#!/usr/bin/env python3
import datetime
import json
import sys
from pathlib import Path

meta_dir = Path(sys.argv[1])
repo_slug = sys.argv[2]
out_path = Path(sys.argv[3])

engines = {}
for meta_file in sorted(meta_dir.rglob("*.meta.json")):
    m = json.loads(meta_file.read_text(encoding="utf-8"))
    eid = m["engine_id"]
    if eid not in engines:
        engines[eid] = {
            "id": eid,
            "name": m["engine_name"],
            "author": m["author"],
            "license": m["license"],
            "description": m["description"],
            "version": m["version"],
            "commit": m["commit"],
            "source_url": m["source_url"],
            "min_ram_mb": m["min_ram_mb"],
            "builds": {}
        }
    apk_name = m["apk_filename"]
    engines[eid]["builds"][m["tier_id"]] = {
        "apk_filename": apk_name,
        "apk_url": f"https://github.com/{repo_slug}/releases/latest/download/{apk_name}",
        "sha256": m["sha256"],
        "size_bytes": m["size_bytes"]
    }

catalog = {
    "schema_version": 1,
    "generated_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "repository": f"https://github.com/{repo_slug}",
    "tiers_priority": [
        "arm64-v8.4a-i8mm",
        "arm64-v8.2a-dotprod",
        "arm64-v8a"
    ],
    "engines": list(engines.values())
}

out_path.write_text(json.dumps(catalog, indent=2) + "\n", encoding="utf-8")
print(f"Wrote {out_path} with {len(catalog['engines'])} engines")
