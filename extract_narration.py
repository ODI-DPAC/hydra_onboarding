#!/usr/bin/env python3
"""Extract speaker notes from Quarto Reveal.js HTML slides into numbered text files.

Parses each leaf <section> inside <div class="slides"> and writes the text of
its <aside class="notes"> (ignoring any embedded <style> or <script> tags that
Quarto injects) to <output-dir>/<slide_number>.txt (1-indexed).
"""

from __future__ import annotations

import argparse
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

BLOCK_TAGS = frozenset({"p", "div", "li", "br", "h1", "h2", "h3", "h4", "h5", "h6", "blockquote"})
IGNORED_TAGS = frozenset({"style", "script"})


class RevealNotesParser(HTMLParser):
    """Extract speaker notes for each leaf slide in a Reveal.js HTML deck."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.slides: list[str | None] = []
        self._in_slides = False
        self._slides_div_depth = 0
        self._section_stack: list[dict[str, object]] = []
        self._in_notes = False
        self._notes_aside_depth = 0
        self._ignored_depth = 0

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        attr_map = dict(attrs)
        classes = (attr_map.get("class") or "").split()

        if not self._in_slides:
            if tag == "div" and "slides" in classes:
                self._in_slides = True
                self._slides_div_depth = 1
            return

        if tag == "div":
            self._slides_div_depth += 1

        if tag == "section":
            if self._section_stack:
                self._section_stack[-1]["has_child_section"] = True
            self._section_stack.append({"has_child_section": False, "notes_chunks": []})
            return

        if self._section_stack and tag == "aside" and not self._in_notes and "notes" in classes:
            self._in_notes = True
            self._notes_aside_depth = 1
            return

        if self._in_notes:
            if tag == "aside":
                self._notes_aside_depth += 1
            if tag in IGNORED_TAGS:
                self._ignored_depth += 1
            elif self._ignored_depth == 0 and tag == "br":
                self._append_note_chunk("\n")

    def handle_endtag(self, tag: str) -> None:
        if not self._in_slides:
            return

        if tag == "div":
            self._slides_div_depth -= 1

        if self._in_notes:
            if tag in IGNORED_TAGS and self._ignored_depth > 0:
                self._ignored_depth -= 1
                return
            if self._ignored_depth == 0 and tag in BLOCK_TAGS:
                self._append_note_chunk("\n\n")
            if tag == "aside":
                self._notes_aside_depth -= 1
                if self._notes_aside_depth == 0:
                    self._in_notes = False
                    self._ignored_depth = 0
            if self._slides_div_depth == 0:
                self._in_slides = False
            return

        if tag == "section" and self._section_stack:
            frame = self._section_stack.pop()
            if not frame["has_child_section"]:
                raw = "".join(frame["notes_chunks"])
                cleaned = _clean_notes(raw)
                self.slides.append(cleaned if cleaned else None)
            return

        if tag == "div" and self._slides_div_depth == 0:
            self._in_slides = False

    def handle_data(self, data: str) -> None:
        if self._in_notes and self._ignored_depth == 0:
            self._append_note_chunk(data)

    def _append_note_chunk(self, text: str) -> None:
        if self._section_stack:
            self._section_stack[-1]["notes_chunks"].append(text)


def _clean_notes(raw: str) -> str:
    paragraphs = [
        re.sub(r"\s+", " ", part).strip()
        for part in re.split(r"\n{2,}", raw)
    ]
    return "\n\n".join(p for p in paragraphs if p)


def extract_slide_notes(html_path: Path) -> list[str | None]:
    parser = RevealNotesParser()
    parser.feed(html_path.read_text(encoding="utf-8"))
    parser.close()
    return parser.slides


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Extract Quarto Reveal.js speaker notes to <output-dir>/<slide_number>.txt."
    )
    parser.add_argument(
        "--input",
        type=Path,
        default=Path("slide_outputs/onboarding.html"),
        help="Path to the rendered Reveal.js HTML file (default: slide_outputs/onboarding.html)",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("video_output/narration_text"),
        help="Directory for extracted narration text files (default: video_output/narration_text)",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()

    if not args.input.is_file():
        print(f"Error: input HTML file not found: {args.input}", file=sys.stderr)
        return 1

    slides = extract_slide_notes(args.input)
    if not slides:
        print(f"Error: no slides found in {args.input}", file=sys.stderr)
        return 1

    args.output_dir.mkdir(parents=True, exist_ok=True)

    for idx, notes in enumerate(slides, start=1):
        out_file = args.output_dir / f"{idx}.txt"
        if not notes:
            print(f"[slide {idx}] No speaker notes found; skipping {out_file}")
            continue
        out_file.write_text(notes + "\n", encoding="utf-8")
        print(f"[slide {idx}] Wrote {out_file}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
