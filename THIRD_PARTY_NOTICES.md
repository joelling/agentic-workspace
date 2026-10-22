# Third-party notices

This framework includes material adapted from the third-party projects below. Each entry names
the source, the exact version it was taken from, the files in this repository derived from it,
and the license under which it is used. How each upstream item was adapted, including the ones
that were skipped, is recorded in [`harnesses/SKILLS-PORT.md`](harnesses/SKILLS-PORT.md).

## mattpocock/skills

- **Source:** https://github.com/mattpocock/skills
- **Version:** commit `ed37663cc5fbef691ddfecd080dff42f7e7e350d`, fetched 2026-07-21
- **License:** MIT (full text below)

Files in this repository that are adapted from it:

| Upstream | Adapted into |
|---|---|
| `skills/productivity/grilling` | `harnesses/base/skills/grilling/SKILL.md` |
| `skills/engineering/tdd` (with `tests.md`, `mocking.md`) | `harnesses/develop/skills/tdd/` and `harnesses/develop/process/21-tdd.md` |
| `skills/engineering/diagnosing-bugs` (with `scripts/hitl-loop.template.sh`) | `harnesses/develop/skills/diagnosing-bugs/` and `harnesses/develop/process/22-diagnosing-bugs.md` |
| `skills/engineering/codebase-design` (with `DEEPENING.md`, `DESIGN-IT-TWICE.md`) | `harnesses/develop/skills/codebase-design/` and `harnesses/develop/process/20-codebase-design.md` |
| `skills/engineering/code-review` | `harnesses/develop/agents/code-reviewer.md` |
| `skills/productivity/writing-great-skills` (with `GLOSSARY.md`) | `harnesses/base/skills/workflow-update/SKILL.md` and `docs/playbook/10-contributing-and-extending.md` |

Author names are kept out of the agent-facing files listed above on purpose, so they cannot leak
into product artefacts the agent writes. This file is where the attribution lives.

```
MIT License

Copyright (c) 2026 Matt Pocock

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
