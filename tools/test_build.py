import tempfile, unittest
from pathlib import Path
from build import ROOT, render, quote
from import_local_snapshot import strip_sources

class RecoveryTests(unittest.TestCase):
    def test_removes_embedded_sources_with_quotes_and_multiline_escapes(self):
        text = 'o[1]["Source"]="old\\\"code"\no[2]["Source"]="old\\\ncode"\nkeep_this()'
        cleaned = strip_sources(text)
        self.assertNotIn("old", cleaned)
        self.assertIn("keep_this()", cleaned)

    def test_rejects_incomplete_snapshot(self):
        with self.assertRaises(ValueError):
            strip_sources('o[1]["Source"]="one"')

    def test_changed_gameplay_source_reaches_output(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for rel in ["world/scene.luau","world/finalize.luau","world/extensions.luau","src/MayhemServer.server.luau","src/MayhemClient.client.luau"]:
                path = root/rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text((ROOT/rel).read_text(encoding="utf-8"),encoding="utf-8")
            server = root/"src/MayhemServer.server.luau"
            server.write_text(server.read_text(encoding="utf-8") + "\n-- CLOUD_BUILD_SENTINEL\n",encoding="utf-8")
            self.assertIn("CLOUD_BUILD_SENTINEL", "".join(render(root)))

    def test_control_characters_fail_before_studio_install(self):
        with self.assertRaises(ValueError):
            quote("bad\x00source")

if __name__ == "__main__":
    unittest.main()

