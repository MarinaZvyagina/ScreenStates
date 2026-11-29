#!/usr/bin/env python3
"""Summarizes added/removed/changed public/open declarations in Sources/,
versus a base git ref, as a markdown PR comment body. A lightweight,
line-diff-based alternative to `swift package diagnose-api-breaking-changes`
(which only flags breaking changes, not a full human-readable summary) --
see .github/workflows/tests.yml's api-surface-diff-comment job.

Usage: api-surface-diff.py <base-ref>
Prints nothing (and exits 0) if there's no public/open diff to report.
"""
import re
import subprocess
import sys

DECL_RE = re.compile(r"^(public|open)\b.*")
# The identifier right after the declaration keyword(s) -- used to pair an
# ADDED line with a REMOVED line that's really the same symbol's signature
# changing, rather than two unrelated lines.
SYMBOL_RE = re.compile(
    r"^(?:public|open)\s+(?:final\s+|static\s+|override\s+|mutating\s+)*"
    r"(?:class|struct|enum|protocol|func|var|let|init|typealias)\s+"
    r"([A-Za-z0-9_]+)"
)


def symbol_key(line):
    match = SYMBOL_RE.match(line.strip())
    return match.group(1) if match else line.strip()


def main():
    base_ref = sys.argv[1]
    diff = subprocess.run(
        ["git", "diff", "--unified=0", f"{base_ref}...HEAD", "--", "Sources/**/*.swift"],
        capture_output=True,
        text=True,
        check=True,
    ).stdout

    added, removed = [], []
    for raw_line in diff.splitlines():
        if raw_line.startswith("+++") or raw_line.startswith("---"):
            continue
        if raw_line.startswith("+"):
            stripped = raw_line[1:].strip()
            if DECL_RE.match(stripped):
                added.append(stripped)
        elif raw_line.startswith("-"):
            stripped = raw_line[1:].strip()
            if DECL_RE.match(stripped):
                removed.append(stripped)

    added_keys = {symbol_key(line): line for line in added}
    removed_keys = {symbol_key(line): line for line in removed}
    changed_keys = added_keys.keys() & removed_keys.keys()

    changed = [(removed_keys[key], added_keys[key]) for key in sorted(changed_keys)]
    pure_added = sorted(line for key, line in added_keys.items() if key not in changed_keys)
    pure_removed = sorted(line for key, line in removed_keys.items() if key not in changed_keys)

    if not (pure_added or pure_removed or changed):
        return

    print("### Public API surface diff")
    print()
    print("Line-diff-based summary versus the base branch -- a doc-comment-only")
    print("change won't show up here, and neither will one that doesn't touch")
    print("the declaration's own line.")
    print()
    if pure_added:
        print("**Added:**")
        for line in pure_added:
            print(f"- `{line}`")
        print()
    if pure_removed:
        print("**Removed:**")
        for line in pure_removed:
            print(f"- `{line}`")
        print()
    if changed:
        print("**Changed:**")
        for before, after in changed:
            print(f"- `{before}` → `{after}`")
        print()


if __name__ == "__main__":
    main()
