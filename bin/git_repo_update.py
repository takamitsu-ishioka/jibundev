# git_repo_update.sh から呼ぶ。説明はそちらに書く。
import json, os, shutil, subprocess, sys, tempfile
from datetime import datetime

R = sys.argv[1]
say = lambda m: print(f"git_repo_update: {m}", file=sys.stderr)


def git(*a, ok=False):
    p = subprocess.run(["git", "-C", R, *a], capture_output=True)
    if p.returncode and not ok:
        stop(f"git {a[0]}: {p.stderr.decode(errors='replace').strip()}")
    return p.stdout if p.returncode == 0 else None


def stop(why):
    say(f"not updated, nothing was changed. {why}. Next: fix it and run this again")
    sys.exit(1)


names = lambda b: {x.decode("utf-8", "surrogateescape") for x in (b or b"").split(b"\0") if x}
one = lambda *a: git(*a).decode().strip()
blob = lambda rev, p: git("cat-file", "blob", f"{rev}:{p}", ok=True)
full = lambda p: os.path.join(R, p)


def mine_of(p):
    return open(full(p), "rb").read() if os.path.isfile(full(p)) else None


def sound(p, data):
    """合わせた結果が、文法として壊れていないか。"""
    with tempfile.NamedTemporaryFile(suffix=os.path.basename(p)) as f:
        f.write(data); f.flush()
        try:
            if p.endswith(".sh"): return subprocess.run(["bash", "-n", f.name], capture_output=True).returncode == 0
            if p.endswith(".py"): compile(data, p, "exec")
            if p.endswith(".json"): json.loads(data)
        except (SyntaxError, ValueError):
            return False
    return True


def join(b, m, t):
    """行が重ならなければ合わせた中身、重なれば None。"""
    if any(x is None or b"\0" in x for x in (b, m, t)): return None
    with tempfile.TemporaryDirectory() as d:
        for n, x in (("m", m), ("b", b), ("t", t)):
            with open(os.path.join(d, n), "wb") as f: f.write(x)
        p = subprocess.run(["git", "merge-file", "-p", "m", "b", "t"], cwd=d, capture_output=True)
    return p.stdout if p.returncode == 0 else None


if git("symbolic-ref", "-q", "HEAD", ok=True) is None: stop("the repository is not on a branch")
if any(os.path.exists(os.path.join(R, one("rev-parse", "--git-path", x))) for x in ("MERGE_HEAD", "rebase-merge", "rebase-apply", "CHERRY_PICK_HEAD")):
    stop("another git operation is not finished")
if git("rev-parse", "@{u}", ok=True) is None: stop("the branch has no upstream")
git("fetch", "-q")
head, up = one("rev-parse", "HEAD"), one("rev-parse", "@{u}")
base = git("merge-base", head, up, ok=True)
if base is None: stop("the author's history has nothing in common with yours")
base = base.decode().strip()
if up == base:
    say("already the newest. Next: nothing to do")
    sys.exit(0)

theirs = names(git("ls-tree", "-r", "--name-only", "-z", up))
mine = names(git("diff", "--name-only", "--no-renames", "-z", base)) | (names(git("ls-files", "-o", "-z")) & theirs)
if any(os.path.islink(full(p)) for p in mine): stop("a link was changed; this tool handles only plain files")
if any(os.path.isdir(full(p)) for p in mine): stop("a file became a folder; this tool handles only plain files")
write, report = {}, []
for p in sorted(mine):
    b, m, t = blob(base, p), mine_of(p), blob(up, p)
    if m == t: continue
    new, kind = m, "mine"
    if t != b:
        new, kind = join(b, m, t), "merged"
        if new is None or not sound(p, new): new, kind = m, "kept"
    write[p] = (new, os.access(full(p), os.X_OK))
    report.append((kind, p))

stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
keep = os.path.join(R, one("rev-parse", "--git-path", "before_update"), stamp)
if mine:
    for p in mine:
        if os.path.isfile(full(p)):
            os.makedirs(os.path.dirname(os.path.join(keep, p)), exist_ok=True)
            shutil.copy2(full(p), os.path.join(keep, p))
if head != base: git("branch", f"before_update_{stamp}", head)
git("reset", "-q", "--hard", up)
for p, (data, x) in write.items():
    if data is None:
        if os.path.exists(full(p)): os.remove(full(p))
        continue
    os.makedirs(os.path.dirname(full(p)), exist_ok=True)
    with open(full(p), "wb") as f: f.write(data)
    mode = os.stat(full(p)).st_mode
    os.chmod(full(p), mode | 0o111 if x else mode & ~0o111)
for k, p in report: print(f"{k}\t{p}")
say(f"updated {base[:7]} -> {up[:7]}" + (f"; what you had is in {keep}" if mine else "") + (f" and the branch before_update_{stamp}" if head != base else ""))
left = [p for k, p in report if k == "kept"]
if left: say(f"{len(left)} files were changed by both you and the author; yours are kept: {' '.join(left)}. Next: ask the AI to compare them with the author's (git diff HEAD -- <file>)")
else: say("Next: use it as usual")
