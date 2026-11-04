"""Offline package integrity checks, not Roblox engine/play tests."""
from pathlib import Path
import json, struct
from build import ROOT, render, get_inputs

def main():
    inputs = get_inputs(ROOT)
    server = inputs["src/MayhemServer.server.luau"]
    client = inputs["src/MayhemClient.client.luau"]
    assert "MovingMayhem" in server and "MayhemHUD" in client
    assert 'Instance.new("Script")' in inputs["world/scene.luau"]
    assert '["Source"]=' not in inputs["world/scene.luau"], "Stale embedded Source"
    assert "Box=Vector3.new(-17,1.85,-9)" in server, "Keep first-order map and server layout aligned"
    assert "CFrame.new(-17,1.85,-9)" in inputs["world/finalize.luau"]
    chunks = render()
    assert len(chunks) > 1
    for chunk in chunks:
        assert len(chunk.encode("utf-8")) < 200000, "Studio Source limit"
    for p in ["snapshots/MovingMayhem-current.rbxm", "snapshots/local-place-unverified.rbxl"]:
        assert (ROOT/p).read_bytes().startswith(b"<roblox!"), p
    manifest = json.loads((ROOT/"docs/IMPORTED-SNAPSHOT.json").read_text(encoding="utf-8"))
    import hashlib
    for path, info in manifest["files"].items():
        if path.startswith("snapshots/"):
            assert hashlib.sha256((ROOT/path).read_bytes()).hexdigest() == info["sha256"], "Snapshot changed"
    print(f"PASS: required files, snapshot hashes, source separation, map alignment, {len(chunks)} bounded chunks")
    print("NOT TESTED HERE: Roblox semantics, multiplayer, actual mobile input, full install in Studio.")

if __name__ == "__main__":
    main()

