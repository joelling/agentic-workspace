"""Shared library for the trigger-eval harness (scripts/evals/).

Stdlib-only, like graph-compile and handoff. Loads each skill's frontmatter
name+description — exactly the surface the agent routes on before a skill is
invoked — composes per-role menus the same way `scripts/harness use` does
(base ∪ role, role winning a name clash), and scores utterances against a menu
deterministically:

  - quoted-phrase hits: the descriptions' house style lists trigger phrases in
    double quotes (`Triggers on: "story map", ...`). A phrase whose tokens
    appear as a contiguous token run inside the utterance is a strong, specific
    signal; a longer phrase is more specific than a shorter one. Phrases
    containing <placeholders> are skipped.
  - content-token overlap: the fallback and tiebreak — the share of the
    utterance's content tokens (stopwords dropped) present in the description.

The scorer is a deterministic CANARY for the real router (the model), not a
model simulation: a verbatim fixture row asserts that documented trigger
vocabulary still routes uniquely through the menu text. Tier 2
(scripts/evals/run --model) asks an actual model the same question.
"""
import os
import re

ROLES = ("discovery", "definition", "design", "develop")

_FRONTMATTER = re.compile(r"^---\n(.*?)\n---\n", re.S)
_QUOTED = re.compile(r'"([^"]+)"')
_TOKEN = re.compile(r"[a-z0-9]+")

# Minimal stopword set for the content-overlap fallback only — phrase matching
# keeps every token, because documented phrases like "what do we know about"
# are mostly stopwords and must still match as a sequence.
STOPWORDS = frozenset(
    "a an and are as at be but by do does for from has have how in into is it its of on or "
    "our that the their them then this to up we what when where which who with your you".split()
)

NONE_OVERLAP_MAX = 0.4  # an expect-none utterance must stay below this everywhere


def _field(fm, key):
    """Value of a frontmatter key, joining folded (`>`/`|`) continuation lines."""
    out, grab = [], False
    for ln in fm.split("\n"):
        if grab:
            if ln.startswith((" ", "\t")):
                out.append(ln.strip())
                continue
            break
        m = re.match(rf"{key}:\s*(.*)$", ln)
        if m:
            v = m.group(1).strip()
            if v in (">", "|", ">-", "|-"):
                grab = True
            else:
                return v
    return " ".join(out)


def load_harness_skills(root):
    """{harness: {skill-name: description}} for base + every role, from frontmatter."""
    skills = {}
    for harness in ("base",) + ROLES:
        skills[harness] = {}
        skills_dir = os.path.join(root, "harnesses", harness, "skills")
        if not os.path.isdir(skills_dir):
            continue
        for name in sorted(os.listdir(skills_dir)):
            path = os.path.join(skills_dir, name, "SKILL.md")
            if not os.path.isfile(path):
                continue
            with open(path, encoding="utf-8") as fh:
                m = _FRONTMATTER.match(fh.read())
            fm = m.group(1) if m else ""
            desc = _field(fm, "description")
            skills[harness][_field(fm, "name") or name] = desc
    return skills


def menu(skills, role):
    """The composed skill surface for a role: base ∪ role, role wins on a clash
    (mirrors assemble_dir in scripts/harness)."""
    out = dict(skills.get("base", {}))
    out.update(skills.get(role, {}))
    return out


def tokens(text):
    """All tokens, lowercased, punctuation-split (no stopword removal)."""
    return _TOKEN.findall(text.lower())


def content_tokens(text):
    return [t for t in tokens(text) if t not in STOPWORDS]


def quoted_phrases(desc):
    """Trigger phrases from the description's quoted spans, as token tuples.
    Placeholder phrases ("build <name>") are skipped."""
    out = []
    for span in _QUOTED.findall(desc or ""):
        if "<" in span:
            continue
        toks = tuple(tokens(span))
        if toks:
            out.append(toks)
    return out


def _contains_seq(hay, needle):
    n = len(needle)
    return n > 0 and any(tuple(hay[i : i + n]) == needle for i in range(len(hay) - n + 1))


def score(utterance, desc):
    """(phrase_len, overlap): longest matched quoted phrase in tokens, and the
    utterance's content-token coverage in the description. Tuple-comparable."""
    utt_all = tokens(utterance)
    phrase_len = max(
        (len(p) for p in quoted_phrases(desc) if _contains_seq(utt_all, p)), default=0
    )
    utt_content = set(content_tokens(utterance))
    overlap = (
        len(utt_content & set(content_tokens(desc or ""))) / len(utt_content)
        if utt_content
        else 0.0
    )
    return (phrase_len, round(overlap, 4))


def rank(utterance, role_menu):
    """Skills ranked best-first by score tuple, then name for stability."""
    return sorted(
        ((name, score(utterance, desc)) for name, desc in role_menu.items()),
        key=lambda kv: (-kv[1][0], -kv[1][1], kv[0]),
    )


def verdict(utterance, expect, role_menu, require_phrase=False):
    """(passed, detail) for one fixture row under the deterministic scorer.

    expect == "none": nothing may phrase-hit, and the best overlap must stay
    below NONE_OVERLAP_MAX. Otherwise: the expected skill must be the STRICT
    argmax (a tie is an ambiguity, and fails). With require_phrase (verbatim
    rows), the win must additionally come through a documented quoted phrase —
    bare token overlap is too weak to survive a description edit, which is
    exactly the regression this tier exists to catch."""
    ranking = rank(utterance, role_menu)
    top_name, top_score = ranking[0]
    if expect == "none":
        if top_score[0] == 0 and top_score[1] < NONE_OVERLAP_MAX:
            return True, "no skill reaches the trigger bar"
        return False, f"'{top_name}' still scores {top_score}"
    if top_name != expect:
        exp_score = dict(ranking).get(expect)
        return False, f"top is '{top_name}' {top_score}; '{expect}' scored {exp_score}"
    if require_phrase and top_score[0] == 0:
        return False, "no documented (quoted) trigger phrase matches — description lost its trigger vocabulary?"
    if len(ranking) > 1 and ranking[1][1] == top_score:
        return False, f"tie with '{ranking[1][0]}' at {top_score} — ambiguous trigger"
    return True, f"{top_score} vs next '{ranking[1][0]}' {ranking[1][1]}" if len(ranking) > 1 else "only skill"


def phrase_collisions(role_menu):
    """{phrase: [skills]} for quoted phrases claimed by 2+ skills in one menu —
    the mechanical ambiguity canary (advisory; some are deliberate umbrellas)."""
    claims = {}
    for name, desc in role_menu.items():
        for p in set(quoted_phrases(desc)):
            claims.setdefault(p, []).append(name)
    return {" ".join(p): sorted(names) for p, names in claims.items() if len(names) > 1}
