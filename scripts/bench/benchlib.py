"""Shared helpers for the graph-vs-grep benchmark (scripts/bench/).

Self-contained, stdlib-only. Deleting scripts/bench/ removes the whole benchmark
with zero impact on the rest of the workspace.

The vocabulary here (ID prefixes, register home paths) mirrors the *public*
schema documented in harnesses/base/GRAPH-SCHEMA.md — it is NOT read from any
compiled graph. That keeps the "without graph" baseline honest: it uses only
knowledge a person has by reading the schema doc, never the compiled index.
"""
import os
import subprocess

WIDTH = 5  # zero-pad every numeric id (DS-00001) so ripgrep -w never prefix-collides

# Register home files (consolidated registers hold every entity of a kind as a
# `### PREFIX-n` block or a `| FLD-n |` row). Matches graph-schema.json "home".
HOME = {
    "BR":  "requirements/process-flows/business-rules-register.md",
    "EXC": "requirements/process-flows/exception-register.md",
    "INT": "requirements/ia/integration-register.md",
    "DF":  "requirements/ia/data-flows.md",
    "SCR": "requirements/ia/screen-inventory.md",
    "FLD": "requirements/ia/data-dictionary.md",
}
STORIES_DIR = "requirements/stories"
PERSONAS_DIR = "research/user-models/personas"


def fid(prefix, n):
    """Canonical zero-padded id, e.g. fid('DS', 1) -> 'DS-00001'."""
    return f"{prefix}-{n:0{WIDTH}d}"


def prefix_of(eid):
    return eid.split("-", 1)[0]


def study_dir(j):
    """Folder that defines study STU-j (folder name carries the id)."""
    return f"research/studies/{fid('STU', j)}_topic"


def study_file(j):
    return f"{study_dir(j)}/study-outcome.md"


def home_file(eid):
    """Relative path of the file that DEFINES entity eid (its graph node path).

    Uses only the documented home convention, not the compiled graph.
    """
    p = prefix_of(eid)
    if p == "DS":
        return f"{STORIES_DIR}/{eid}.md"
    if p == "PER":
        return f"{PERSONAS_DIR}/{eid}.md"
    if p == "STU":
        return study_file(int(eid.split("-")[1]))
    return HOME.get(p)


def rg(pattern, *paths, flags=()):
    """Run ripgrep, return matching lines (stdout split). Empty on no match.

    ripgrep exits 1 on "no matches" — that is not an error here.

    --no-ignore: the corpora live under the git-ignored generated/ tree, so
    without this ripgrep would treat every corpus file as ignored and match
    nothing. Hidden dirs (.graph/, .clawvault/) are still skipped (no --hidden),
    which is what we want — those compiled outputs must not pollute a grep.
    """
    cmd = ["rg", "--no-heading", "--color=never", "--no-ignore",
           *flags, pattern, *paths]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode not in (0, 1):
        raise RuntimeError(f"rg failed ({r.returncode}): {r.stderr.strip()}")
    return [ln for ln in r.stdout.splitlines() if ln]


def rg_files(pattern, root, flags=()):
    """ripgrep -l: relative paths of files containing pattern, sorted."""
    out = rg(pattern, root, flags=("-l", *flags))
    return sorted(os.path.relpath(p, root) for p in out)
