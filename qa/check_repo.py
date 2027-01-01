#!/usr/bin/env python3
"""Repository privacy, secret, and mod-integrity checks for CI and local runs."""

from __future__ import annotations

import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
BINARY_EXTS = {
    ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico",
    ".zip", ".pck", ".exe", ".dll", ".mp4", ".mov", ".mkv", ".avi",
}
SELF_PATH = "qa/check_repo.py"

PRIVACY_RULES: list[tuple[str, re.Pattern[str]]] = [
    (
        "private_ip",
        re.compile(
            r"\b(?:10\.\d{1,3}\.\d{1,3}\.\d{1,3}"
            r"|192\.168\.\d{1,3}\.\d{1,3}"
            r"|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b"
        ),
    ),
    (
        "unc_or_smb_path",
        re.compile(
            r"(?:\\\\|//)(?:10\.|192\.168\.|172\.(?:1[6-9]|2\d|3[01])\.)|My_Book",
            re.IGNORECASE,
        ),
    ),
    (
        "local_user_path",
        re.compile(r"(?:C:\\Users\\|/Users/|/home/|[D-Z]:\\)", re.IGNORECASE),
    ),
    (
        "personal_machine_info",
        re.compile(
            r"(?:i7-10875H|i7-14700HX|RTX\s*2060|RTX\s*4070"
            r"|este equipo|esta m[áa]quina|en esta m[áa]quina|otro PC)",
            re.IGNORECASE,
        ),
    ),
    (
        "unrelated_internal_refs",
        re.compile(r"(?:Galactus|t3chn0gu4rd14n|cbk914|riseup\.net|\bUsuario\b)", re.IGNORECASE),
    ),
    (
        "secret_or_token",
        re.compile(
            r"(?:ghp_[A-Za-z0-9]{20,}"
            r"|gho_[A-Za-z0-9]{20,}"
            r"|github_pat_[A-Za-z0-9_]{20,}"
            r"|sk-[A-Za-z0-9]{20,}"
            r"|AKIA[0-9A-Z]{16}"
            r"|-----BEGIN [A-Z ]*PRIVATE KEY-----)"
        ),
    ),
]


def list_tracked_files() -> list[str]:
    result = subprocess.run(
        ["git", "ls-files"],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=True,
    )
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def check_privacy(files: list[str]) -> list[str]:
    errors: list[str] = []
    for rel in files:
        if rel == SELF_PATH:
            continue
        path = ROOT / rel
        if not path.is_file() or path.suffix.lower() in BINARY_EXTS:
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        for lineno, line in enumerate(text.splitlines(), start=1):
            for rule_name, pattern in PRIVACY_RULES:
                match = pattern.search(line)
                if match:
                    errors.append(
                        f"{rel}:{lineno}: [{rule_name}] matched '{match.group(0)}'"
                    )
    return errors


def check_mod_integrity() -> list[str]:
    errors: list[str] = []
    mod_dir = ROOT / "mods" / "defilade_trailer_creator"

    json_docs: dict[str, object] = {}
    for name in ("mod.json", "locales.json", "example.json"):
        path = mod_dir / name
        try:
            json_docs[name] = json.loads(path.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"mods/defilade_trailer_creator/{name}: invalid JSON ({exc})")

    locales = json_docs.get("locales.json")
    if isinstance(locales, dict) and isinstance(locales.get("en"), dict) and isinstance(locales.get("es"), dict):
        en_keys = set(locales["en"].keys())
        es_keys = set(locales["es"].keys())
        for missing in sorted(en_keys - es_keys):
            errors.append(f"locales.json: missing 'es' key '{missing}'")
        for missing in sorted(es_keys - en_keys):
            errors.append(f"locales.json: missing 'en' key '{missing}'")
        for lang in ("en", "es"):
            for key, value in locales[lang].items():
                if not isinstance(value, str) or not value.strip():
                    errors.append(f"locales.json: empty value for '{lang}.{key}'")
    elif "locales.json" in json_docs:
        errors.append("locales.json: expected top-level 'en' and 'es' dictionaries")

    root_agents = ROOT / "AGENTS.md"
    mod_agents = mod_dir / "AGENTS.md"
    if root_agents.read_bytes() != mod_agents.read_bytes():
        errors.append("AGENTS.md and mods/defilade_trailer_creator/AGENTS.md differ")

    root_credits = ROOT / "docs" / "CREDITS.txt"
    mod_credits = mod_dir / "CREDITS.txt"
    if root_credits.read_bytes() != mod_credits.read_bytes():
        errors.append("docs/CREDITS.txt and mods/defilade_trailer_creator/CREDITS.txt differ")

    mod_meta = json_docs.get("mod.json")
    if isinstance(mod_meta, dict):
        version = str(mod_meta.get("version", ""))
        panel_text = (mod_dir / "panel.gd").read_text(encoding="utf-8")
        bridge_text = (mod_dir / "bridge.gd").read_text(encoding="utf-8")
        if f'"  {version}"' not in panel_text:
            errors.append(f"panel.gd: version string does not match mod.json ({version})")
        if f'"version":"{version}"' not in bridge_text:
            errors.append(f"bridge.gd: version string does not match mod.json ({version})")

    return errors


def main() -> int:
    files = list_tracked_files()
    errors = check_privacy(files) + check_mod_integrity()
    if errors:
        print("CI CHECK FAILED:")
        for err in errors:
            print(f"  - {err}")
        return 1
    print(f"CI CHECK PASS: {len(files)} tracked files scanned, privacy & integrity OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
