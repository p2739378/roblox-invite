"""Create and verify a portable Cloud handoff archive."""
from pathlib import Path
import hashlib, json, zipfile
from build import ROOT

def main():
    files = sorted(p for p in ROOT.rglob("*") if p.is_file()
                   and "__pycache__" not in p.parts and ".git" not in p.parts
                   and not p.name.endswith((".pyc", ".lock")))
    manifest_path = ROOT / "PACKAGE-MANIFEST.json"
    files = [p for p in files if p != manifest_path]
    manifest = {p.relative_to(ROOT).as_posix(): {
        "bytes": p.stat().st_size, "sha256": hashlib.sha256(p.read_bytes()).hexdigest()
    } for p in files}
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    files.append(manifest_path)
    target = ROOT.parent / (ROOT.name + ".zip")
    temporary = target.with_suffix(".zip.tmp")
    with zipfile.ZipFile(temporary, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for path in files:
            archive.write(path, arcname=ROOT.name + "/" + path.relative_to(ROOT).as_posix())
    with zipfile.ZipFile(temporary) as archive:
        if archive.testzip() is not None:
            raise ValueError("Archive CRC failed")
        for rel, info in manifest.items():
            content = archive.read(ROOT.name + "/" + rel)
            if hashlib.sha256(content).hexdigest() != info["sha256"]:
                raise ValueError("Archive content mismatch: " + rel)
    temporary.replace(target)
    print(f"Verified archive: {target.name}; {len(files)} files; {target.stat().st_size} bytes")

if __name__ == "__main__":
    main()

