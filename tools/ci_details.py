#!/usr/bin/env python3
"""Make docs/ci-details.md from the inputs of the shared workflows and actions.

Usage: python3 tools/ci_details.py [--check]

With --check, the script writes nothing. It fails when docs/ci-details.md
is not the same as the text that it makes.
"""
import pathlib
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "ci-details.md"

HEAD = """# Shared CI: details

This file gives the inputs and secrets of each shared workflow and action.
`tools/ci_details.py` makes this file from the YAML files. Do not edit it.
After you change an input, run `python3 tools/ci_details.py`.

The header comment of each YAML file tells what it does and shows a caller.
"""


def cell(value):
    """Return a value as text for one cell of a Markdown table."""
    if value is None or value == "":
        return ""
    if isinstance(value, bool):
        value = "true" if value else "false"
    text = " ".join(str(value).split())
    return "`" + text.replace("|", "\\|") + "`"


def text(value):
    """Return a description as one line of Markdown table text."""
    return " ".join(str(value or "").split()).replace("|", "\\|")


def inputs_table(inputs, typed):
    """Return the Markdown table lines of a mapping of inputs."""
    if not inputs:
        return ["No inputs.", ""]
    if typed:
        lines = ["| Input | Type | Default | Description |", "| --- | --- | --- | --- |"]
    else:
        lines = ["| Input | Default | Description |", "| --- | --- | --- |"]
    for name, spec in inputs.items():
        spec = spec or {}
        default = "(required)" if spec.get("required") else cell(spec.get("default"))
        row = [f"`{name}`"]
        if typed:
            row.append(spec.get("type", ""))
        row += [default, text(spec.get("description"))]
        lines.append("| " + " | ".join(row) + " |")
    return lines + [""]


def workflow_section(path):
    """Return the Markdown lines of one reusable workflow."""
    doc = yaml.safe_load(path.read_text())
    # (PyYAML reads the key "on" as True)
    on = doc.get("on", doc.get(True)) or {}
    call = on.get("workflow_call") if isinstance(on, dict) else None
    if call is None:
        return []
    call = call or {}
    lines = [f"## {path.name}", "", f"Name: {doc.get('name', path.stem)}.", ""]
    lines += inputs_table(call.get("inputs"), typed=True)
    secrets = call.get("secrets") or {}
    if secrets:
        lines += ["| Secret | Required | Description |", "| --- | --- | --- |"]
        for name, spec in secrets.items():
            spec = spec or {}
            req = "yes" if spec.get("required") else "no"
            lines.append(f"| `{name}` | {req} | {text(spec.get('description'))} |")
        lines.append("")
    return lines


def action_section(path):
    """Return the Markdown lines of one composite action."""
    doc = yaml.safe_load(path.read_text())
    name = path.parent.name
    lines = [f"## actions/{name}", "", f"{text(doc.get('description'))}.", ""]
    return lines + inputs_table(doc.get("inputs"), typed=False)


def render():
    """Return the full text of docs/ci-details.md."""
    lines = [HEAD, "# Reusable workflows", ""]
    for path in sorted((ROOT / ".github" / "workflows").glob("*.yml")):
        lines += workflow_section(path)
    lines += ["# Composite actions", ""]
    for path in sorted((ROOT / "actions").glob("*/action.yml")):
        lines += action_section(path)
    return "\n".join(lines).rstrip() + "\n"


def main(argv):
    """Write docs/ci-details.md, or with --check compare it."""
    new = render()
    if "--check" in argv:
        old = OUT.read_text() if OUT.exists() else ""
        if old != new:
            print("docs/ci-details.md is out of date: run python3 tools/ci_details.py")
            return 1
        print("docs/ci-details.md is up to date")
        return 0
    OUT.write_text(new)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
