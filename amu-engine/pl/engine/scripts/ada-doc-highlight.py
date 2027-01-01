#!/usr/bin/env python3
"""Post-procesor HTML z gnatdoc: kolorowanie Ada, UTF-8, czyszczenie ramek AMU."""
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
STR_PAT = re.compile(r'("(?:""|[^"\n])*"|&quot;(?:&quot;&quot;|(?!&quot;).)*?&quot;)')
NUM_PAT = re.compile(r"\b(\d[\d_]*(?:\.[\d_]+)?(?:[eE][+-]?[\d_]+)?)\b")
HTML_TAG_PAT = re.compile(r"<[^>]+>")
HTML_ENT_PAT = re.compile(r"&(?:amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);")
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
DT_ITEM_RE = re.compile(r"<dt\b[^>]*>.*?</dt>", re.DOTALL | re.IGNORECASE)
SNIPPET_RE = re.compile(
    r'(<pre class="?ada-code-snippet"?><code>)(.*?)(</code></pre>)',
    re.DOTALL,
)
HTML_TAG_RE = re.compile(r"(<html\b[^>]*>)", re.IGNORECASE)
AMU_HDR_RE = re.compile(
    r"(?:={4,}\s*)?PROJECT:\s.*?(?:CREATED:\s*\S+(?:\s*={4,})?|={4,})",
    re.DOTALL,
)
SEC_EQ_RE = re.compile(
    r"={4,}\s*(?:[^\n=<>]{1,90}?\s*)?={4,}",
    re.DOTALL,
)
SEC_DASH_RE = re.compile(
    r"-{4,}\s*(?:[^\n\-<>]{1,90}?\s*)?-{4,}",
    re.DOTALL,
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


def _extract_amu_desc(hdr_block: str) -> str:
    m_ext = re.search(
        r"DESCRIPTION:\s*(.*?)(?:\s*-{4,}|\s*PATH:|\s*CREATED:|\s*={4,}|$)",
        hdr_block,
        re.DOTALL,
    )
    if not m_ext:
        return ""
    return re.sub(r"\s+", " ", m_ext.group(1)).strip()


def _strip_section_banners(text: str) -> str:
    def _clean_match(m: re.Match[str]) -> str:
        inner = re.sub(r"^[=\-\s]+|[=\-\s]+$", "", m.group(0))
        if ". " in inner or len(inner) > 85:
            return m.group(0)
        return " "
    out = SEC_EQ_RE.sub(_clean_match, text)
    out = SEC_DASH_RE.sub(_clean_match, out)
    out = re.sub(r"={4,}|-{4,}", " ", out)
    return re.sub(r"\s+", " ", out).strip()


def _clean_paragraph_body(raw_body: str) -> str | None:
    if "PROJECT:" in raw_body and any(k in raw_body for k in AMU_META_KEYS[1:]):
        if AMU_HDR_RE.search(raw_body):
            replaced = AMU_HDR_RE.sub(
                lambda m: (_extract_amu_desc(m.group(0)) + " "), raw_body
            )
            return _strip_section_banners(replaced)
        return _extract_amu_desc(raw_body)
    if "====" in raw_body or "----" in raw_body:
        return _strip_section_banners(raw_body)
    return None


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
            lambda m: (
                f'{m.group(1)}<div class="doc-desc-box">{m.group(2).strip()}</div>'
                if m.group(2).strip()
                else m.group(0)
            ),
            text,
            count=1,
        )
    def _compact_dl(m: re.Match[str]) -> str:
        inner = m.group(1)
        if "<p" in inner.lower():
            return m.group(0)
        stripped = DT_ITEM_RE.sub("", inner)
        stripped = re.sub(r"</?dd\b[^>]*>", "", stripped, flags=re.IGNORECASE)
        if not stripped.strip():
            return f'<dl class="doc-params-compact">{inner}</dl>'
        return m.group(0)
    return DL_RE.sub(_compact_dl, text)


def highlight_code_part(text: str) -> str:
    tags: list[str] = []
    strings: list[str] = []
    ents: list[str] = []
    def _save_tag(m: re.Match[str]) -> str:
        tags.append(m.group(0))
        return f"__HTML_TAG_{len(tags) - 1}__"
    def _save_str(m: re.Match[str]) -> str:
        strings.append(m.group(0))
        return f"__ADA_STR_{len(strings) - 1}__"
    def _save_ent(m: re.Match[str]) -> str:
        ents.append(m.group(0))
        return f"__HTML_ENT_{len(ents) - 1}__"
    protected = HTML_TAG_PAT.sub(_save_tag, text)
    protected = STR_PAT.sub(_save_str, protected)
    protected = HTML_ENT_PAT.sub(_save_ent, protected)
    highlighted = KW_PAT.sub(r'<span class="k">\1</span>', protected)
    highlighted = NUM_PAT.sub(r'<span class="n">\1</span>', highlighted)
    for idx, ent in enumerate(ents):
        highlighted = highlighted.replace(f"__HTML_ENT_{idx}__", ent)
    for idx, s in enumerate(strings):
        highlighted = highlighted.replace(f"__ADA_STR_{idx}__", f'<span class="s">{s}</span>')
    for idx, tag in enumerate(tags):
        highlighted = highlighted.replace(f"__HTML_TAG_{idx}__", tag)
    return highlighted


def highlight_line(line: str) -> str:
    line_tags: list[str] = []
    def _save_lt(m: re.Match[str]) -> str:
        line_tags.append(m.group(0))
        return f"__HL_TAG_{len(line_tags) - 1}__"
    masked = HTML_TAG_PAT.sub(_save_lt, line)
    comment_idx = -1
    in_q = False
    in_ent_q = False
    pos = 0
    while pos < len(masked):
        if not in_q and not in_ent_q and masked[pos:pos + 2] == "--":
            comment_idx = pos
            break
        if not in_ent_q and masked[pos] == '"':
            if in_q and pos + 1 < len(masked) and masked[pos + 1] == '"':
                pos += 2
                continue
            in_q = not in_q
        elif not in_q and masked.startswith("&quot;", pos):
            if in_ent_q and masked.startswith("&quot;&quot;", pos):
                pos += 12
                continue
            in_ent_q = not in_ent_q
            pos += 6
            continue
        pos += 1
    if comment_idx != -1:
        res = highlight_code_part(masked[:comment_idx]) + f'<span class="c">{masked[comment_idx:]}</span>'
    else:
        res = highlight_code_part(masked)
    for idx, tag in enumerate(line_tags):
        res = res.replace(f"__HL_TAG_{idx}__", tag)
    return res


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
