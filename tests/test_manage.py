"""Regression tests for the Hyprland fragment, without a running compositor."""
import os
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

from extras import manage


class ManagedConfigTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        home = Path(tmp.name) / "Тест профиля"
        home.mkdir()
        self.saved = home / ".managed-path"
        for change in (
            patch.dict(os.environ, HOME=str(home)),
            patch.object(manage, "folder", home),
            patch.object(manage, "saved", self.saved),
            patch.object(manage.time, "sleep"),
            patch.object(manage, "ctl", return_value=""),
        ):
            self.ctl = change.start()
            self.addCleanup(change.stop)
        self.home = home

    def test_disable_keeps_later_edits(self):
        for suffix in ("conf", "lua"):
            with self.subTest(suffix=suffix):
                path = self.home / f"hyprland.{suffix}"
                path.write_bytes(b"original")
                manage.enable("none")
                self.assertIn(b"QC-BLACK BEGIN", path.read_bytes())
                with path.open("ab") as output:
                    output.write(b"later edit")
                manage.disable()
                self.assertEqual(path.read_bytes(), b"originallater edit")
                self.assertFalse(self.saved.exists())
                path.unlink()

    def test_reload_error_rolls_back(self):
        for suffix in ("conf", "lua"):
            with self.subTest(suffix=suffix):
                path = self.home / f"hyprland.{suffix}"
                path.write_bytes(b"original\n")
                self.ctl.side_effect = ["", "ok", "invalid config", "ok"]
                with self.assertRaisesRegex(SystemExit, "Восстановлен"):
                    manage.enable("none")
                self.assertEqual(path.read_bytes(), b"original\n")
                self.assertFalse(self.saved.exists())
                path.unlink()

    def test_ambiguous_config_is_untouched(self):
        paths = [self.home / f"hyprland.{ext}" for ext in ("conf", "lua")]
        for path in paths:
            path.write_bytes(b"original")
        with self.assertRaises(SystemExit):
            manage.enable("none")
        self.ctl.assert_not_called()
        for path in paths:
            self.assertEqual(path.read_bytes(), b"original")
        self.assertFalse(self.saved.exists())
