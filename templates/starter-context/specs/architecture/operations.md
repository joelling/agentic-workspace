<!-- artifact: specs/architecture/operations.md | mode: design-architecture | updated: <DATE> | evidence: decisions/; requirements/ia/integration-register.md -->

# Operations — Architecture (v0.1)

> **Answers: *how do we run and pay for it?*** Deployment, environments, backups, monitoring,
> scheduling infrastructure, and the run-cost view. Cost as a *decision input* belongs in the
> `ADR-<n>` that chose the provider — this file carries the operative view, not the comparison.

## §1 · Deploy, backups, environments

<!-- - **Deploy:** how the app reaches each environment
     - **Backups:** what is backed up, how often, and how a restore is actually tested
     - **Monitoring / uptime:** what watches it, and who hears the alarm
     - **Environments:** local / staging / prod, and when a new one is justified
     Any obligation created by a provider's free-tier caveat is a STANDING ops obligation — record it
     here, and name it as such, so it is not rediscovered as an incident. -->

## §2 · Scheduling

<!-- The app's server-initiated cadence, if any — distinct from infra keep-alives. State the binding
     (what schedules it), and the semantics that matter: is a missed tick superseded or retried? Does
     a failed delivery re-send? The evaluators themselves belong in runtime.md; the schedule here. -->

## §3 · Run cost

<!-- The operative view: what it costs to run today, and the one decision that would change that.
     Provider pricing rots — avoid tabulating per-provider numbers here; keep the comparison in the
     ADR where it is a dated decision input, and keep this to the conclusion. -->
