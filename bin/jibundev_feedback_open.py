# jibundev_feedback_open.sh の中身。単独では実行しない。
# stdin: 1 行目が件名、2 行目は空行、3 行目以降が本文。
# stdout: 作者宛てのメール作成画面の URL（mailto: か Gmail）。
# 個人情報・秘密らしいものを見つけたら URL を出さずに exit 1。
import re
import sys
import urllib.parse

BASENAME = "jibundev_feedback_open.sh"
AUTHOR = "y.kisaburo@gmail.com"  # 「作ったひと」のページ（author.md）に載せている作者の連絡先
SUBJECT_PREFIX = "[JibunDev] "
MAILTO_SOFT_LIMIT = 2000  # これより長い mailto: は、メールソフトによっては途中で切れる
# Gmail の作成画面は URL が 8,201 文字から 400 Bad Request を返した（2026-12-12 に curl で確かめた）。余裕を見て 8,000
# 日本語は 1 文字が 9 文字（%E3%81%82 など）になるので、本文はおよそ 800 字まで
GMAIL_HARD_LIMIT = 8000

# 送る前に除くべきもの。見つけたら止める（AI の出力を AI に判定させず、ここで機械的に見る）
SENSITIVE = [
    ("Windows のユーザー名を含むパス", re.compile(r"[A-Za-z]:\\+Users\\+(?!<)[^\\\s]+", re.IGNORECASE)),
    ("Windows のユーザー名を含むパス", re.compile(r"/mnt/[a-z]/Users/(?!<)[^/\s]+", re.IGNORECASE)),
    ("Windows のユーザー名を含むパス", re.compile(r"wsl\.localhost/[^/\s]+/mnt/[a-z]/Users/(?!<)[^/\s]+", re.IGNORECASE)),
    ("Anthropic の鍵", re.compile(r"sk-ant-[A-Za-z0-9_\-]{8,}")),
    ("AWS の鍵", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("GitHub の鍵", re.compile(r"\b(ghp|gho|ghs|ghu)_[A-Za-z0-9]{20,}|\bgithub_pat_[A-Za-z0-9_]{20,}")),
    ("秘密鍵", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("パスワードらしい行", re.compile(r"(password|passwd|パスワード)\s*[:=：]\s*\S+", re.IGNORECASE)),
]


def fail(message, next_step):
    print(f"{BASENAME}: {message}", file=sys.stderr)
    print(f"Next: {next_step}", file=sys.stderr)
    sys.exit(1)


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("mailto", "gmail"):
        fail("expected one argument: mailto or gmail", "call this through jibundev_feedback_open.sh")
    kind = sys.argv[1]

    text = sys.stdin.read().replace("\r\n", "\n")
    lines = text.split("\n")
    subject = lines[0].strip()
    if not subject:
        fail("the first line (subject) is empty", "write the subject on line 1, a blank line, then the body")
    if len(lines) < 3 or lines[1].strip() != "":
        fail("line 2 must be blank", "write the subject on line 1, a blank line, then the body")
    body = "\n".join(lines[2:]).strip("\n")
    if not body:
        fail("the body is empty", "write what happened, what you expected, and what you tried")

    found = []
    for number, line in enumerate(text.split("\n"), start=1):
        for label, pattern in SENSITIVE:
            if pattern.search(line):
                found.append((number, label))
    if found:
        for number, label in found:
            print(f"{BASENAME}: line {number}: {label}", file=sys.stderr)
        fail(
            f"{len(found)} possible personal or secret item(s) found; nothing was opened",
            "remove or replace them (e.g. C:\\Users\\<name>), show the draft to the user again, then rerun",
        )

    if not subject.startswith(SUBJECT_PREFIX):
        subject = SUBJECT_PREFIX + subject

    if kind == "mailto":
        # mailto: の本文の改行は CRLF（RFC 6068）。LF だけだと 1 行につながるメールソフトがある
        query = urllib.parse.urlencode(
            {"subject": subject, "body": body.replace("\n", "\r\n")}, quote_via=urllib.parse.quote
        )
        url = f"mailto:{AUTHOR}?{query}"
        if len(url) > MAILTO_SOFT_LIMIT:
            print(
                f"{BASENAME}: warning: the mailto URL is {len(url)} characters; some mail apps cut it short. "
                "If the body is cut, use gmail or shorten the body",
                file=sys.stderr,
            )
    else:
        query = urllib.parse.urlencode(
            {"view": "cm", "fs": "1", "to": AUTHOR, "su": subject, "body": body},
            quote_via=urllib.parse.quote,
        )
        url = f"https://mail.google.com/mail/?{query}"
        if len(url) > GMAIL_HARD_LIMIT:
            fail(
                f"the Gmail URL is {len(url)} characters, over {GMAIL_HARD_LIMIT}; Gmail answers 400 Bad Request. Nothing was opened",
                "shorten the body (Japanese: about 800 characters) and show the draft to the user again, then rerun",
            )

    # 利用者が許可を出す前に宛先まで見えるように、開く中身を一か所にまとめて出す（2026-12-12 の試験で、宛先を見せたのが開いた後だった）
    app = "Windows の既定のメールソフト" if kind == "mailto" else "ブラウザーの Gmail"
    print(f"{BASENAME}: to:      {AUTHOR}（JibunDev の作者）", file=sys.stderr)
    print(f"{BASENAME}: subject: {subject}", file=sys.stderr)
    print(f"{BASENAME}: body:    {len(body)} characters", file=sys.stderr)
    print(f"{BASENAME}: opens:   {app}", file=sys.stderr)
    print(url)


main()
