"""Tries job_suspended_explain.bash in a real terminal (a pty). Called by job_suspended_explain_test.sh. argv: the .bash file, a work folder."""
import os, pty, select, sys, time
FILE, W = sys.argv[1:]
rc, fake = W + "/rc", W + "/claude_launch.sh"
open(rc, "w").write(f'PS1="$ "\nPROMPT_COMMAND="LAST=1"\n. "{FILE}"\n. "{FILE}"\n')  # twice: once is enough
open(fake, "w").write("#!/bin/bash\nkill -STOP 0\nsleep 30\n"); os.chmod(fake, 0o755)  # suspends itself, as a program in raw mode does
pid, fd = pty.fork()
if pid == 0: os.execvp("bash", ["bash", "--noprofile", "--rcfile", rc, "-i"])
def read(until, limit=5.0, quiet=0.4):
    out, end, last = "", time.time() + limit, time.time()
    while time.time() < end and not (until in out and time.time() - last > quiet):
        if select.select([fd], [], [], 0.05)[0]:
            try: out += os.read(fd, 65536).decode(errors="replace"); last = time.time()
            except OSError: break
    return out
def say(text, until="$ "): os.write(fd, text.encode()); return read(until)
fails = 0
def t(name, ok):
    global fails; print(("ok   " if ok else "FAIL ") + name); fails += not ok
Q = "What just happened?"
read("$ "); os.write(fd, b"sleep 30\n"); time.sleep(0.5)
o = say("\x1a"); t("Ctrl+Z: said once, with the way back", o.count(Q) == 1 and "type  fg" in o and "The program is paused" in o)
t("Enter on an empty line: not again", Q not in say("\n"))
os.write(fd, b"fg\n"); time.sleep(0.5); t("fg, then Ctrl+Z: said again", say("\x1a").count(Q) == 1)
say("kill %1; wait 2>/dev/null\n")
o = say(fake + "\n"); t("Claude Code: by name, and the conversation is there", o.count(Q) == 1 and "Claude Code is paused" in o and "conversation is still there" in o)
say("kill -KILL %1; wait 2>/dev/null\n")
say("(exit 148)\n"); t("the same number with nothing suspended: silent", Q not in say("\n"))
say("false\n"); t("the status of the last command is kept", "status=1" in say('echo "status=$?"\n'))
t("your own PROMPT_COMMAND still runs", "last=1" in say('echo "last=$LAST"\n'))
os.write(fd, b"exit\n"); os.waitpid(pid, 0); sys.exit(bool(fails))
