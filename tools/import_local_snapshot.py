"""One-time import of an existing local prototype; never needs credentials."""
from pathlib import Path
import argparse, hashlib, json, re, shutil

ROOT = Path(__file__).resolve().parents[1]

def strip_sources(text):
    pattern = re.compile(r'^o\[\d+\]\["Source"\]=', re.M)
    count = 0
    while (match := pattern.search(text)):
        start = match.end()
        if text[start] != '"':
            raise ValueError("Expected exported Luau quoted Source")
        end = start + 1
        while end < len(text):
            if text[end] == "\\":
                end += 2
            elif text[end] == '"':
                end += 1
                break
            else:
                end += 1
        else:
            raise ValueError("Unterminated exported Source")
        text = text[:start] + '""' + text[end:]
        count += 1
        # Blank assignments must no longer match the next search.
        text = text[:match.start()] + text[match.start():].replace('["Source"]=""', '["Source"] = ""', 1)
    if count != 2:
        raise ValueError(f"Expected 2 embedded scripts, got {count}")
    return text

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    args = parser.parse_args()
    source = args.source.resolve()
    if source == ROOT or ROOT in source.parents:
        raise ValueError("Use the original project directory")
    for folder in ["src", "docs", "qa/studio", "snapshots", "world", "assets/images", "assets/models"]:
        (ROOT / folder).mkdir(parents=True, exist_ok=True)
    copied = []
    for rel in ["src/MayhemServer.server.luau", "src/MayhemClient.client.luau"]:
        shutil.copy2(source / rel, ROOT / rel)
        copied.append(rel)
    for name in ["GAME-DESIGN.md", "MAP-NOTES.md", "RELEASE-STATUS.md"]:
        shutil.copy2(source / name, ROOT / "docs" / name)
    for item in (source / "qa").glob("*.luau"):
        shutil.copy2(item, ROOT / "qa/studio" / item.name)
    for name, target in [
        ("MovingMayhem-current.rbxm", "snapshots/MovingMayhem-current.rbxm"),
        ("MovingMayhem.rbxl", "snapshots/local-place-unverified.rbxl"),
        ("MovingMayhem-restore-latest.luau", "snapshots/native-restore-reference.luau"),
    ]:
        shutil.copy2(source / name, ROOT / target)
        copied.append(target)
    scene = strip_sources((source / "RESTORE-IN-BLANK-PLACE.luau").read_text(encoding="utf-8"))
    (ROOT / "world/scene.luau").write_text(scene, encoding="utf-8", newline="\n")
    entries = {}
    for rel in copied:
        path = ROOT / rel
        entries[rel] = {"bytes": path.stat().st_size, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
    (ROOT / "docs/IMPORTED-SNAPSHOT.json").write_text(
        json.dumps({"imported_on": "2026-11-04", "files": entries,
                    "note": "Hashes describe import baseline, not future edited sources. The rbxl snapshot freshness is unverified."},
                   indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("Imported map, canonical sources, native snapshots and Studio QA")

if __name__ == "__main__":
    main()

