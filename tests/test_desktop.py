import unittest
from subprocess import CompletedProcess
from unittest.mock import patch
from extras import desktop


def ok(text=""):
    return CompletedProcess([], 0, text, "")


class DesktopTest(unittest.TestCase):
    scan = r':90:WPA2:aa\:bb\:cc\:dd\:ee\:ff:Дом\: 5 ГГц'

    def test_scan(self):
        rows = desktop.networks(self.scan+"\n:89:WPA2:bad:ignored")
        self.assertEqual(rows,[("aa:bb:cc:dd:ee:ff","Дом: 5 ГГц","WPA2","90",False)])

    @patch.object(desktop, "run")
    def test_no_wifi_secret_in_arguments(self, run):
        run.side_effect = [ok("enabled"),ok(self.scan),ok("0"),CompletedProcess([],1),
                           ok("secret pass\n"),ok(),ok()]
        desktop.wifi()
        connect = run.call_args_list[5]
        self.assertEqual(connect.kwargs["input"], "secret pass\n")
        for call in run.call_args_list:
            self.assertNotIn("secret pass", " ".join(call.args))

    @patch.object(desktop, "run")
    def test_cancel_wifi(self, run):
        run.side_effect = [ok("enabled"),ok(self.scan),CompletedProcess([],1)]
        with self.assertRaises(SystemExit):
            desktop.wifi()
        self.assertEqual(run.call_count,3)

    @patch.object(desktop.shutil, "which",return_value="pkexec")
    @patch.object(desktop, "run")
    def test_no_install_without_confirmation(self, run, which):
        run.side_effect = [ok("mousepad 1"),CompletedProcess([],1)]
        with self.assertRaises(SystemExit):
            desktop.install(["mousepad"])
        self.assertEqual(run.call_count,2)
        self.assertIn("--yesno",run.call_args.args)

    @patch.object(desktop.shutil, "which",return_value="editor")
    @patch.object(desktop.sp, "Popen")
    def test_no_terminal(self, popen, which):
        for key in ["editor","files","software","network"]:
            desktop.open_tool(key)
            self.assertNotIn(popen.call_args.args[0][0], ("kitty","nano","htop","nmtui"))
