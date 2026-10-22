<!-- artifact: product-context/requirements/journeys/task-flows/<task-slug>.md | mode: design-journeys | updated: <YYYY-MM-DD> | evidence: <journey>@vN -->

## Task Flow: <Task Name>
**Persona:** <Name> PER-NNN [[PER-NNN]]
**Parent journey:** <journey name, stage>
**Trigger:** <what initiates this task>
**Success criteria:** <how the user knows they're done>

### Flow (happy path)
1. <Action> → <Outcome>
2. <Action> → <Outcome>

### Fork and failure points — pointers only
Name where the path forks or can fail, then stop. `design-process-flows` enumerates the branches and
registers them as `BR-NN` rules and `EXC-NN` behaviour.

| Step | Kind | What is unresolved here |
|---|---|---|
| 2 | decision | <the choice faced, not its options> |
| 3 | failure | <what can go wrong, not the recovery> |
