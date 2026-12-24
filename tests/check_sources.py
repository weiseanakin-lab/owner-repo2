import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
SERVER = (SRC / "ServerScriptService" / "GameServer.server.lua").read_text(encoding="utf-8")
CLIENT = (SRC / "StarterPlayer" / "StarterPlayerScripts" / "GameClient.client.lua").read_text(encoding="utf-8")


class SourceTests(unittest.TestCase):
    def test_project_json_and_paths(self):
        project = json.loads((ROOT / "default.project.json").read_text(encoding="utf-8"))
        self.assertEqual(project["name"], "Tauben-Simulator")
        for relative in (
            "src/ReplicatedStorage",
            "src/ServerScriptService",
            "src/StarterPlayer/StarterPlayerScripts",
        ):
            self.assertTrue((ROOT / relative).is_dir(), relative)

    def test_no_diamond_content(self):
        for path in SRC.rglob("*.lua"):
            content = path.read_text(encoding="utf-8").casefold()
            self.assertNotIn("diamant", content, str(path))
            self.assertNotIn("diamond", content, str(path))

    def test_client_actions_have_server_handlers(self):
        actions = set(re.findall(r'actionEvent:FireServer\("([^"]+)"', CLIENT))
        handlers = set(re.findall(r"handlers\.([A-Za-z]+)\s*=\s*function", SERVER))
        self.assertTrue(actions)
        self.assertEqual(actions - handlers, set())

    def test_client_remotes_are_created_by_server(self):
        created = set(re.findall(r'CreateRemote\("(?:RemoteEvent|RemoteFunction)", "([^"]+)"\)', SERVER))
        requested = set(re.findall(r'remotes:WaitForChild\("([^"]+)"\)', CLIENT))
        self.assertTrue(created)
        self.assertEqual(requested - created, set())

    def test_client_cannot_supply_authoritative_values(self):
        self.assertIsNone(re.search(r"payload\.(Coins|Strength|TrainingLevel|UnlockedWorld)", SERVER))

    def test_no_invalid_cframe_method_calls(self):
        for path in SRC.rglob("*.lua"):
            content = path.read_text(encoding="utf-8")
            self.assertNotIn(":CFrame(", content, str(path))
            self.assertNotIn(".Primary =", content, str(path))


if __name__ == "__main__":
    unittest.main()
