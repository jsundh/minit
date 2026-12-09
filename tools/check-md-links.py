"""Fail when a relative markdown link or heading anchor does not resolve."""

import html
import re
import subprocess
import sys
import unicodedata
from collections.abc import Iterator
from pathlib import Path
from urllib.parse import unquote

LINK_PATTERN = re.compile(r"\]\(([^)\s]+)\)")
ATX_HEADING_PATTERN = re.compile(r"^ {0,3}#{1,6}(?:[ \t]+|$)(.*?)(?:[ \t]+#+)?[ \t]*$")
SETEXT_HEADING_PATTERN = re.compile(r"^ {0,3}(?:=+|-+)[ \t]*$")
FENCE_PATTERN = re.compile(r"^ {0,3}(`{3,}|~{3,})")
INLINE_LINK_PATTERN = re.compile(r"!?\[([^]]*)\]\([^)]*\)")
HTML_TAG_PATTERN = re.compile(r"<[^>]+>")
MARKUP_PATTERN = re.compile(r"(?<!\\)(\*{1,3}|~{1,2}|`+)(.+?)(?<!\\)\1")
UNDERSCORE_MARKUP_PATTERN = re.compile(r"(?<![\\\w])(_{1,3})(.+?)(?<!\\)\1(?!\w)")


def main() -> int:
    root = Path.cwd()
    files = subprocess.run(
        ["git", "ls-files", "-z", "*.md"], capture_output=True, text=True, check=True
    ).stdout.split("\0")[:-1]

    broken = _broken_links(root, files)

    for problem in broken:
        print(problem, file=sys.stderr)
    return 1 if broken else 0


def _broken_links(root: Path, files: list[str]) -> list[str]:
    broken: list[str] = []
    anchors_by_path: dict[Path, set[str]] = {}
    for name in files:
        path = root / name
        if not path.exists() or path.is_symlink():
            continue

        for index, line in _content_lines(path.read_text().splitlines()):
            line_number = index + 1
            for match in LINK_PATTERN.finditer(line):
                destination, separator, fragment = match.group(1).partition("#")
                if "://" in destination or destination.startswith("mailto:"):
                    continue

                target_path = (path.parent / destination).resolve() if destination else path.resolve()
                if not target_path.exists():
                    broken.append(f"{name}:{line_number}: broken link target {destination}")
                    continue

                if not separator or not fragment or target_path.suffix.lower() != ".md" or not target_path.is_file():
                    continue

                anchors = anchors_by_path.get(target_path)
                if anchors is None:
                    anchors = _heading_anchors(target_path)
                    anchors_by_path[target_path] = anchors
                if unquote(fragment) not in anchors:
                    target = destination or name
                    broken.append(f"{name}:{line_number}: broken heading anchor #{fragment} in {target}")

    return broken


def _heading_anchors(path: Path) -> set[str]:
    lines = path.read_text().splitlines()
    anchors: set[str] = set()
    duplicate_counts: dict[str, int] = {}

    for index, line in _content_lines(lines):
        heading = ATX_HEADING_PATTERN.match(line)
        if heading is not None:
            heading_text = heading.group(1)
        elif (
            line.strip()
            and not line.startswith("    ")
            and index + 1 < len(lines)
            and SETEXT_HEADING_PATTERN.fullmatch(lines[index + 1])
        ):
            heading_text = line.strip()
        else:
            continue

        base = _github_anchor(heading_text)
        anchor = base
        while anchor in anchors:
            duplicate_counts[base] = duplicate_counts.get(base, 0) + 1
            anchor = f"{base}-{duplicate_counts[base]}"
        anchors.add(anchor)

    return anchors


def _github_anchor(heading: str) -> str:
    text = html.unescape(heading)
    text = INLINE_LINK_PATTERN.sub(r"\1", text)
    text = HTML_TAG_PATTERN.sub("", text)
    while True:
        plain_text = MARKUP_PATTERN.sub(r"\2", text)
        plain_text = UNDERSCORE_MARKUP_PATTERN.sub(r"\2", plain_text)
        if plain_text == text:
            break
        text = plain_text
    text = re.sub(r"\\(.)", r"\1", text).strip().lower()

    return "".join(
        "-" if character == " " else character
        for character in text
        if character in " -_" or (not character.isspace() and unicodedata.category(character)[0] not in {"C", "P", "S"})
    )


def _content_start(lines: list[str]) -> int:
    if not lines or lines[0].strip() != "---":
        return 0

    for index, line in enumerate(lines[1:], 1):
        if line.strip() == "---":
            return index + 1
    return 0


def _content_lines(lines: list[str]) -> Iterator[tuple[int, str]]:
    closing_fence: re.Pattern[str] | None = None
    for index in range(_content_start(lines), len(lines)):
        line = lines[index]
        if closing_fence is not None:
            if closing_fence.fullmatch(line):
                closing_fence = None
            continue

        fence = FENCE_PATTERN.match(line)
        if fence is not None:
            marker = fence.group(1)
            closing_fence = re.compile(rf"^ {{0,3}}{re.escape(marker[0])}{{{len(marker)},}}[ \t]*$")
            continue

        yield index, line


if __name__ == "__main__":
    raise SystemExit(main())
