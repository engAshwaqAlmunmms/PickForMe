#!/usr/bin/env python3
"""Builds PickForMe/Resources/Activities.json from the plain-text activity lists.

Usage: python3 Scripts/generate_activities.py

Each line in activities_<category>.txt is:
Title|Emoji|Minutes|Difficulty(e/m/c)|Description|Step;Step;Step|Item,Item

Each line in activities_<category>.ar.txt is the Arabic translation of the line
in the same position:
Title|Description|Step;Step;Step|Item,Item
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCES = {
    "atHome": ROOT / "Scripts" / "activities_at_home.txt",
    "goOut": ROOT / "Scripts" / "activities_go_out.txt",
}
OUTPUT = ROOT / "PickForMe" / "Resources" / "Activities.json"
DIFFICULTY = {"e": "easy", "m": "medium", "c": "challenging"}


def slug(text: str) -> str:
    return "".join(c.lower() if c.isalnum() else "-" for c in text).strip("-").replace("--", "-")


def parse(category: str, path: pathlib.Path) -> list[dict]:
    items = []
    for number, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        parts = line.split("|")
        if len(parts) != 7:
            sys.exit(f"{path.name}:{number}: expected 7 fields, got {len(parts)}")
        title, emoji, minutes, difficulty, description, steps, required = (p.strip() for p in parts)
        items.append({
            "seedKey": f"{category}.{slug(title)}",
            "title": title,
            "emoji": emoji,
            "category": category,
            "duration": int(minutes),
            "difficulty": DIFFICULTY[difficulty],
            "description": description,
            "instructions": [s.strip() for s in steps.split(";") if s.strip()],
            "requiredItems": [r.strip() for r in required.split(",") if r.strip()],
        })
    return items


def lines(path: pathlib.Path) -> list[tuple[int, str]]:
    return [
        (number, raw.strip())
        for number, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1)
        if raw.strip() and not raw.strip().startswith("#")
    ]


def add_arabic(items: list[dict], path: pathlib.Path) -> None:
    rows = lines(path)
    if len(rows) != len(items):
        sys.exit(f"{path.name}: {len(rows)} translations for {len(items)} activities")
    for item, (number, line) in zip(items, rows):
        parts = [p.strip() for p in line.split("|")]
        if len(parts) != 4:
            sys.exit(f"{path.name}:{number}: expected 4 fields, got {len(parts)}")
        title, description, steps, required = parts
        item["ar"] = {
            "title": title,
            "description": description,
            "instructions": [s.strip() for s in steps.split(";") if s.strip()],
            "requiredItems": [r.strip() for r in required.split(",") if r.strip()],
        }
        if not title or not item["ar"]["instructions"]:
            sys.exit(f"{path.name}:{number}: missing title or steps")


def main() -> None:
    activities = []
    for category, path in SOURCES.items():
        parsed = parse(category, path)
        titles = [a["title"].lower() for a in parsed]
        dupes = {t for t in titles if titles.count(t) > 1}
        if dupes:
            sys.exit(f"Duplicate titles in {path.name}: {sorted(dupes)}")
        add_arabic(parsed, path.with_suffix(".ar.txt"))
        print(f"{category}: {len(parsed)} activities (with Arabic)")
        activities.extend(parsed)
    keys = [a["seedKey"] for a in activities]
    if len(keys) != len(set(keys)):
        sys.exit("Duplicate seed keys")
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(activities, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {len(activities)} activities to {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
