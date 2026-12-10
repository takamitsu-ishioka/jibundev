import json
import re
import sys


def main():
    with open(sys.argv[1], encoding="utf-8") as f:
        glossary = json.load(f)
    rules = []
    for ja, v in glossary.items():
        if ja.startswith("_"):
            continue
        for bad in v.get("avoid", []):
            rules.append((re.compile(re.escape(bad), re.IGNORECASE), bad, v["en"], ja))
    found = 0
    for name in sys.stdin.read().split("\n"):
        name = name.strip()
        if not name:
            continue
        with open(name, encoding="utf-8") as f:
            for no, line in enumerate(f, 1):
                for rx, bad, en, ja in rules:
                    if rx.search(line):
                        print(f"{name}\t{no}\t{bad}\t{en}\t{ja}")
                        found += 1
    sys.exit(2 if found else 0)


main()
