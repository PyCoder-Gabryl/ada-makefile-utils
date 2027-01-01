#!/usr/bin/env python3
"""Post-procesor kolorowania skladni Ada, UTF-8 i czyszczenia ramek AMU w HTML z gnatdoc."""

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

KW_PAT = re.compile(
    r"\b(" + "|".join(sorted(ADA_KEYWORDS, key=len, reverse=True)) + r")\b",
    re.IGNORECASE,
)
STR_PAT = re.compile(r'("(?:""|[^"\n])*")')
NUM_PAT = re.compile(r"\b(\d[\d_]*(?:\.[\d_]+)?(?:[eE][+-]?[\d_]+)?)\b")

BROKEN_SPAN_RE = re.compile(
    r'<span class=<span class="s">"[kscn]"</span>>(.*?)</span>', re.DOTALL
)
OLD_SPAN_RE = re.compile(r'<span class="[kscn]">(.*?)</span>', re.DOTALL)
PARA_RE = re.compile(
    r"<p>(.*?)(?:</p>|(?=<(?:p|h[1-6]|dl|dt|dd|ul|ol|pre|header|footer|div)\b"
    r"|</(?:dl|body|html)\b|$))",
    re.DOTALL | re.IGNORECASE,
)
DESC_BOX_RE = re.compile(
    r"(<h2>Description</h2>\s*)<p>(.*?)(?:</p>|(?=<(?:p|h[1-6]|dl|dt|dd|ul|ol|pre|div)\b"
    r"|</(?:body|html)\b|$))",
    re.DOTALL | re.IGNORECASE,
)
EMPTY_RET_RE = re.compile(
    r"<h5>Return Value</h5>\s*<dl>\s*<dd>\s*(?:</dd>\s*)?</dl>",
    re.IGNORECASE,
)
DL_RE = re.compile(r"<dl>(.*?)</dl>", re.DOTALL | re.IGNORECASE)
SNIPPET_RE = re.compile(
    r'(<pre class="?ada-code-snippet"?><code>)(.*?)(</code></pre>)',
    re.DOTALL,
)
HTML_TAG_RE = re.compile(r"(<html\b[^>]*>)", re.IGNORECASE)
EQ_BANNER_RE = re.compile(r"={4,}.*?={4,}", re.DOTALL)
DASH_BANNER_RE = re.compile(
    r"-{4,}\s*[A-Za-z0-9_/.,:;()\t \-]{0,80}?\s*-{4,}", re.DOTALL
)
AMU_META_KEYS = ("PROJECT:", "AUTHOR:", "EMAIL:", "GITHUB:", "LICENSE:", "PATH:", "CREATED:")
BS_N = chr(92) + "n"


def strip_old_highlights(html_fragment: str) -> str:
    prev = None
    cur = html_fragment
    while cur != prev:
        prev = cur
        cur = BROKEN_SPAN_RE.sub(r"\1", cur)
        cur = OLD_SPAN_RE.sub(r"\1", cur)
    return cur


def _clean_paragraph_body(raw_body: str) -> str | None:
    if "PROJECT:" in raw_body and any(k in raw_body for k in AMU_META_KEYS[1:]):
        m_ext = re.search(
            r"DESCRIPTION:\s*(.*?)(?:\s*={4,}|\s*-{4,}|\s*PATH:|\s*CREATED:|$)",
            raw_body, re.DOTALL,
        )
        if m_ext:
            desc = re.sub(r"\s+", " ", m_ext.group(1)).strip()
            return desc if desc else ""
        return ""

    if not ("====" in raw_body or "----" in raw_body):
        return None

    cleaned = EQ_BANNER_RE.sub(" ", raw_body)
    cleaned = DASH_BANNER_RE.sub(" ", cleaned)
    cleaned = re.sub(r"={4,}|-{4,}", " ", cleaned)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    return cleaned


def clean_amu_description(html_text: str) -> str:
    def _sub(m: re.Match[str]) -> str:
        res = _clean_paragraph_body(m.group(1))
        if res is None:
            return m.group(0)
        return f"<p>{res}</p>" if res else ""

    return PARA_RE.sub(_sub, html_text)


def ensure_utf8_meta(html_text: str) -> str:
    if "charset=" in html_text.lower():
        return html_text
    return HTML_TAG_RE.sub(r'\1\n<meta charset="utf-8">', html_text, count=1)


def enhance_layout(html_text: str) -> str:
    text = EMPTY_RET_RE.sub("", html_text)
    if 'class="doc-desc-box"' not in text:
        text = DESC_BOX_RE.sub(
            lambda m: f'{m.group(1)}<div class="doc-desc-box">{m.group(2).strip()}</div>',
            text,
            count=1,
        )

    def _compact_dl(m: re.Match[str]) -> str:
        inner = m.group(1)
        if "<p" in inner.lower():
            return m.group(0)
        stripped = re.sub(r"<dt>[^<]*|</?dt>|</?dd>", "", inner, flags=re.IGNORECASE)
        if not stripped.strip():
            return f'<dl class="doc-params-compact">{inner}</dl>'
        return m.group(0)

    return DL_RE.sub(_compact_dl, text)


def highlight_code_part(text: str) -> str:
    strings: list[str] = []

    def _save_str(m: re.Match[str]) -> str:
        strings.append(m.group(0))
        return f"__ADA_STR_{len(strings) - 1}__"

    protected = STR_PAT.sub(_save_str, text)
    highlighted = KW_PAT.sub(r'<span class="k">\1</span>', protected)
    highlighted = NUM_PAT.sub(r'<span class="n">\1</span>', highlighted)
    for idx, s in enumerate(strings):
        highlighted = highlighted.replace(
            f"__ADA_STR_{idx}__", f'<span class="s">{s}</span>'
        )
    return highlighted


def highlight_line(line: str) -> str:
    comment_idx = -1
    in_str = False
    pos = 0
    while pos < len(line):
        if not in_str and line[pos:pos + 2] == "--":
            comment_idx = pos
            break
        if line[pos] == '"':
            if not in_str:
                in_str = True
            elif pos + 1 < len(line) and line[pos + 1] == '"':
                pos += 1
            else:
                in_str = False
        pos += 1

    if comment_idx != -1:
        return (
            highlight_code_part(line[:comment_idx])
            + f'<span class="c">{line[comment_idx:]}</span>'
        )
    return highlight_code_part(line)


def process_snippet(snippet_html: str) -> str:
    m = SNIPPET_RE.match(snippet_html)
    if not m:
        return snippet_html
    prefix, body, suffix = m.group(1), m.group(2), m.group(3)
    plain = strip_old_highlights(body).replace(f"'{BS_N}'", "\n")
    colored = "\n".join(highlight_line(ln) for ln in plain.splitlines())
    return prefix + colored + suffix


def process_html_file(path: Path) -> str:
    text = path.read_text(encoding="utf-8", errors="replace")
    text = ensure_utf8_meta(text)
    text = clean_amu_description(text)
    text = enhance_layout(text)
    return SNIPPET_RE.sub(lambda m: process_snippet(m.group(0)), text)


def main() -> int:
    target_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "doc/api").resolve()
    if not target_dir.is_dir():
        return 0
    for f in target_dir.glob("*.html"):
        if f.name == "index.html":
            txt = f.read_text(encoding="utf-8", errors="replace")
            f.write_text(ensure_utf8_meta(txt), encoding="utf-8")
        else:
            f.write_text(process_html_file(f), encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
