#!/usr/bin/env python3
"""Lekki post-procesor statycznego kolorowania składni Ada oraz oczyszczania nagłówków AMU w HTML z gnatdoc."""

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
NL = chr(10)


def clean_amu_description(html_text: str) -> str:
    m_desc = re.search(r"(<h2>Description</h2>\s*<p>)(.*?)(</p>|<h2>|<h4)", html_text, re.DOTALL)
    if not m_desc:
        return html_text
    
    desc_content = m_desc.group(2)
    if "=====" not in desc_content and "DESCRIPTION:" not in desc_content:
        return html_text

    # Spróbuj wyciągnąć czysty tekst po DESCRIPTION:
    m_ext = re.search(r"DESCRIPTION:\s*(.*?)(?:\s*=+|\s*PATH:|$)", desc_content, re.DOTALL)
    if m_ext:
        clean_text = re.sub(r"\s+", " ", m_ext.group(1)).strip()
        clean_text = clean_text.replace("=", "").strip()
        if clean_text:
            new_p = f"<p>{clean_text}</p>"
            return html_text[:m_desc.start(1)] + "<h2>Description</h2>" + new_p + html_text[m_desc.end(3):]

    # Fallback: usuń z treści wszelkie linie zawierające ==== oraz słowa kluczowe metadanych AMU
    lines = desc_content.splitlines()
    filtered = []
    for ln in lines:
        if "=====" in ln or "PROJECT:" in ln or "AUTHOR:" in ln or "LICENSE:" in ln or "PATH:" in ln or "CREATED:" in ln:
            continue
        filtered.append(ln)
    
    clean_text = re.sub(r"\s+", " ", " ".join(filtered)).strip()
    if clean_text:
        new_p = f"<p>{clean_text}</p>"
        return html_text[:m_desc.start(1)] + "<h2>Description</h2>" + new_p + html_text[m_desc.end(3):]

    return html_text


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
    colored = f"{repr(NL)}".join(highlight_line(ln) for ln in lines)
    return prefix + colored + suffix


def process_html_file(path: Path) -> str:
    text = path.read_text(encoding="utf-8", errors="replace")
    text = clean_amu_description(text)
    if "<pre class=ada-code-snippet>" in text:
        def _sub(m: re.Match) -> str:
            return process_snippet(m.group(0))
        text = re.sub(r"<pre class=ada-code-snippet><code>.*?</code></pre>", _sub, text, flags=re.DOTALL)
    return text


def main() -> int:
    target_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "doc/api").resolve()
    if not target_dir.is_dir():
        return 0
    for f in target_dir.glob("*.html"):
        if f.name != "index.html":
            new_html = process_html_file(f)
            f.write_text(new_html, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
