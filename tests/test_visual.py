from pathlib import Path
import os
import unittest
from tempfile import TemporaryDirectory
from unittest.mock import Mock, patch

from shell import notifications, vault


class VisualTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        env = patch.dict(os.environ, XDG_CONFIG_HOME=tmp.name)
        env.start()
        self.addCleanup(env.stop)
        self.run = Mock(return_value="")

    def test_dropin_roundtrip(self):
        base = notifications.location().parent.parent/"dunstrc"
        base.parent.mkdir()
        base.write_text("[global]\n")
        notifications.apply(True, self.run)
        self.assertTrue(notifications.enabled())
        self.assertIn(b"origin = bottom-right", notifications.location().read_bytes())
        notifications.apply(False, self.run)
        self.assertFalse(notifications.location().exists())
        self.assertEqual(base.read_text(), "[global]\n")

    def test_refuse_modified_file(self):
        notifications.apply(True, self.run)
        path = notifications.location()
        path.write_text("custom")
        with self.assertRaises(ValueError):
            notifications.apply(False, self.run)
        self.assertEqual(path.read_text(), "custom")

    def test_reload_failure(self):
        self.run.return_value = None
        with self.assertRaises(ValueError):
            notifications.apply(True, self.run)
        self.assertFalse(notifications.location().exists())

    def test_pins(self):
        self.assertTrue(vault.permitted('favorites', ['firefox', 'kitty']))
        for bad in (['a','a'], [None], [''], 'kitty', list(map(str, range(25)))):
            self.assertFalse(vault.permitted('favorites', bad))

    def test_dock_and_start_survive_restart_independently(self):
        path = Path(os.environ["XDG_CONFIG_HOME"])/"settings.json"
        with patch.object(vault, "SETTINGS", path):
            vault.write(path, {"favorites":["kitty"]})
            cfg = vault.load_prefs()
            self.assertIn(":browser", cfg["dockItems"])
            cfg.update(dockItems=["discord", ":files"], hiddenApps=["game"])
            vault.write(path, cfg)
            restored = vault.load_prefs()
            self.assertEqual(restored["favorites"], ["kitty"])
            self.assertEqual(restored["dockItems"], ["discord", ":files"])
            self.assertEqual(restored["hiddenApps"], ["game"])
            self.assertFalse(vault.permitted("dockItems", ["discord", "discord"]))
            self.assertFalse(vault.permitted("dockItems", [None]))
            self.assertTrue(vault.permitted("dockItems", []))
