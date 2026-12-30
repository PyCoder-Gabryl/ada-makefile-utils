#!/usr/bin/env python3
"""Lekki post-procesor statycznego kolorowania skladni Ada w HTML generowanym przez gnatdoc."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ADA_KEYWORDS = {
    "abort", "abs", "abstract", "accept", "access", "aliased", "all",
    "and", "array", "at", "begin", "body", "case", "constant", "declare",
    "delay", "delta", "digits", "do", "else", "elsif", "end", "entry",
    "exception", "exit", "for", "function", "generic", "goto", "if", "in",
    "interface", "is", "limited", "loop", "mod", "new", "not", "null",
    "of", "or", "others", "out", "overriding", "package", "parallel",
    "pragma", "private", "procedure", "protected", "raise", "range",
    "record", "rem", "renames", "return", "reverse", "select", "separate",
    "some", "subtype", "synchronized", "tagged", "task", "terminate",
    "then", "type", "until", "use", "when", "while", "with", "xor",
}

KW_PAT = re.compile(r"\b(" + "|".join(sorted(ADA_KEYWORDS, key=len, reverse=True)) + r")\b", re.IGNORECASE)
STR_PAT = re.compile(r'("(?:""|[^"\n])*")')
NUM_PAT = re.compile(r"\b(\d[\d_]*(?:\.[\d_]+)?(?:[eE][+-]?[\d_]+)?)\b")


def highlight_line(line: str) -> str:
    comment_idx = -1
    in_str = False
    pos = 0
    while pos < len(line):
        if not in_str and line[pos:pos + 2] == "--":
            comment_idx = pos
            break
        elif line[pos] == '"':
            if not in_str:
                in_str = True
            elif pos + 1 < len(line) and line[pos + 1] == '"':
                pos += 1
            else:
                in_str = False
        pos += 1

    if comment_idx != -1:
        code_part = line[:comment_idx]
        comm_part = line[comment_idx:]
        return highlight_code_part(code_part) + f'<span class="c">{comm_part}</span>'
    return highlight_code_part(line)


def highlight_code_part(text: str) -> str:
    strings: list[str] = []

    def _save_str(m: re.Match) -> str:
        strings.append(m.group(0))
        return f"__ADA_STR_{len(strings) - 1}__"

    protected = STR_PAT.sub(_save_str, text)
    highlighted = KW_PAT.sub(r'<span class="k">\1</span>', protected)
    highlighted = NUM_PAT.sub(r'<span class="n">\1</span>', highlighted)

    for idx, s in enumerate(strings):
        highlighted = highlighted.replace(f"__ADA_STR_{idx}__", f'<span class="s">{s}</span>')
    return highlighted


def process_snippet(snippet_html: str) -> str:
    m = re.match(r"(<pre class=ada-code-snippet><code>)(.*?)(</code></pre>)", snippet_html, re.DOTALL)
    if not m:
        return snippet_html
    prefix, body, suffix = m.group(1), m.group(2), m.group(3)
    lines = body.splitlines()
    colored = '\n'.join(highlight_line(ln) for ln in lines)
    return prefix + colored + suffix


def process_html_file(path: Path) -> None:
    text = path.read_text(encoding="utf-8", errors="replace")
    if "<pre class=ada-code-snippet>" not in text:
        return

    def _sub(m: re.Match) -> str:
        return process_snippet(m.group(0))

    new_text = re.sub(r"<pre class=ada-code-snippet><code>.*?</code></pre>", _sub, text, flags=re.DOTALL)
    if new_text != text:
        path.write_text(new_text, encoding="utf-8")


def main() -> int:
    target_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "doc/api").resolve()
    if not target_dir.is_dir():
        return 0
    for f in target_dir.glob("*.html"):
        if f.name != "index.html":
            process_html_file(f)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
