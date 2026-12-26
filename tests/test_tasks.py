import os
import unittest
from unittest.mock import patch

from extras import manage
from shell import tasks


class TasksTest(unittest.TestCase):
    def test_self_protected(self):
        monitor = tasks.Monitor()
        for first in (True, False):
            row = next(r for r in monitor.sample() if r["pid"] == os.getpid())
            self.assertFalse(row["allowed"])
            self.assertEqual(row["cpu"] is None, first)

    @patch.object(tasks.os, "close")
    @patch.object(tasks.os, "pidfd_open", return_value=42)
    @patch.object(tasks.signal, "pidfd_send_signal")
    @patch.object(tasks, "read_task")
    def test_recheck_before_signal(self, read, send, acquire, close):
        monitor = tasks.Monitor()
        monitor.terminate(12, 45)
        acquire.assert_not_called()
        monitor.previous[(12, 45)] = 100
        for start, allowed in ((46, True), (45, False), (45, True)):
            send.assert_not_called()
            read.return_value = (dict(start=start, allowed=allowed), 0)
            monitor.terminate(12, 45)
            close.assert_called_with(42)
        send.assert_called_once_with(42, tasks.signal.SIGTERM)

    @patch.object(manage.subprocess, "run")
    def test_shortcut(self, run):
        run.return_value.returncode = 0
        for suffix, chord in ((".conf", "CTRL SHIFT, Escape"), (".lua", "CTRL + SHIFT + Escape")):
            run.return_value.stdout = "[]"
            fragment = manage.fragment(suffix, "classic", "keep").decode()
            self.assertTrue(any(chord in line and "tasks" in line for line in fragment.splitlines()))
            run.return_value.stdout = '[{"modmask":5,"key":"Escape"}]'
            self.assertNotIn(chord, manage.fragment(suffix, "classic", "keep").decode())
