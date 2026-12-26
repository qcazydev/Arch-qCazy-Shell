"""Read local process counters while the task manager is open."""
import json
import os
from pathlib import Path
import select
import signal
import sys
import time

PROC = Path("/proc")
PAGE = os.sysconf("SC_PAGE_SIZE") / 1048576
TICKS = os.sysconf("SC_CLK_TCK")
PROTECTED = {"systemd", "Hyprland", "hyprlock", "qs", "quickshell", "dbus-broker"}


def read_task(pid):
    path = PROC / str(pid)
    raw = (path/"stat").read_text(errors="replace")
    head, fields = raw.rsplit(") ", 1)
    name = head.split("(", 1)[1]
    stats = fields.split()
    start = int(stats[19])
    uid = path.stat().st_uid
    allowed = (uid == os.getuid() and pid not in (1, os.getpid(), os.getppid())
               and name not in PROTECTED and stats[0] != "Z")
    return dict(pid=pid, name=name, start=start, state=stats[0], uid=uid,
                rss=round(int(stats[21])*PAGE, 1), allowed=allowed), int(stats[11])+int(stats[12])


class Monitor:
    def __init__(self):
        self.previous = {}
        self.last = time.monotonic()

    def sample(self):
        now = time.monotonic()
        elapsed = max(.001, now-self.last)
        rows, current = [], {}
        for path in PROC.iterdir():
            if not path.name.isdecimal():
                continue
            try:
                row, ticks = read_task(int(path.name))
            except (OSError, ValueError, IndexError):
                continue
            identity = row["pid"], row["start"]
            current[identity] = ticks
            row["cpu"] = (round(max(0,ticks-self.previous[identity])*100/(TICKS*elapsed),1)
                          if identity in self.previous else None)
            rows.append(row)
        self.previous, self.last = current, now
        return rows

    def terminate(self, pid, start):
        if (pid, start) not in self.previous:
            return "Процесс уже завершён"
        fd = os.pidfd_open(pid)
        try:
            row, _ = read_task(pid)
            if row["start"] != start or not row["allowed"]:
                return "Процесс недоступен"
            signal.pidfd_send_signal(fd, signal.SIGTERM)
            return "Запрошено завершение процесса"
        finally:
            os.close(fd)


def main():
    monitor = Monitor()
    message = ""
    while True:
        print(json.dumps(dict(rows=monitor.sample(), message=message)), flush=True)
        message = ""
        if select.select([sys.stdin], [], [], 2)[0]:
            line = sys.stdin.readline()
            if not line:
                break
            try:
                pid, start = map(int,line.split())
                message = monitor.terminate(pid, start)
            except (OSError, ValueError, IndexError, AttributeError):
                message = "Не удалось завершить процесс"


if __name__ == "__main__":
    main()
