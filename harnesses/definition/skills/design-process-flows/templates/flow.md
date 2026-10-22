<!-- artifact: product-context/requirements/process-flows/<flow-slug>.md | mode: design-process-flows | updated: <YYYY-MM-DD> | evidence: <task-flow>@vN -->
**Serves job:** JOB-NNN [[JOB-NNN]]

# <Actor> <verb> — process flow

```mermaid
flowchart TD
    subgraph User
        A[Action step] --> B{Decision question?}
        B -->|Condition A| C[Next step — happy path]
        B -->|Condition B| D[Exception path step]
    end
    subgraph System
        C --> E[Automated system action]
        D --> F[System error handling]
    end
    subgraph External
        E --> G[Third-party service call]
    end
```

## Branches

The diagram is the artefact. Add only what the notation cannot carry: one line per branch with the
reason behind its condition, and the exception behaviour (`EXC-NN [[EXC-NN]]`). Never re-describe a
drawn step.
