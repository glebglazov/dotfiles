---
name: domain-modeling
description: Actively maintain the project's domain model — challenge terms against the glossary, sharpen fuzzy language, and record what settles as glossary deltas and ADRs. Conflict-free under parallel agents and teams via generation-numbered glossary fragments and clash-tolerant ADR ids. Use when a session is changing the project's language or its recorded decisions, on its own or loaded by a workflow that grills a plan.
---

<!-- From mattpocock/skills domain-modeling@984a2c0 (MIT), changed. -->

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. (Merely *reading* `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## File structure

Most repos have a single context:

```
/
├── GLOSSARY.md
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

If a `GLOSSARY-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives:

```
/
├── GLOSSARY-MAP.md
├── docs/
│   └── adr/                          ← system-wide decisions
├── src/
│   ├── ordering/
│   │   ├── GLOSSARY.md
│   │   └── docs/adr/                 ← context-specific decisions
│   └── billing/
│       ├── GLOSSARY.md
│       └── docs/adr/
```

Create files lazily: only when you have something to write. If no `GLOSSARY.md` exists, create one when the first term is resolved. If no `docs/adr/` exists, create it when the first ADR is needed.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update `GLOSSARY.md` right there. Don't batch these up: capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

`GLOSSARY.md` should be totally devoid of implementation details. Do not treat `GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Use the format in [ADR-FORMAT.md](./ADR-FORMAT.md).
## Single-writer override

**Override (negates the "Update GLOSSARY.md inline" section above): never write
the base `GLOSSARY.md` — write a delta op to your own per-session fragment per
[GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md), and treat the glossary you challenge
terms against as the union of base + fragments.** Read
[GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md) before your first write: it has where
fragments live, how a generation is picked, the `+`/`~`/`-` op syntax, and how
a same-generation collision is rendered. This keeps concurrent sessions and
teams conflict-free; the "update `GLOSSARY.md` right there" wording upstream is
the one place this skill deviates, and this line is authoritative.

## Legacy `CONTEXT.md`

A repository set up before upstream renamed the files has `CONTEXT.md` and
`CONTEXT-MAP.md` instead of `GLOSSARY.md` and `GLOSSARY-MAP.md`. Where no
`GLOSSARY.md` exists, its `CONTEXT.md` is the base glossary, and every
`GLOSSARY.md` above means that file. Never create a `GLOSSARY.md` beside it, and
never rename it yourself. [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md) has the
full rule.

The upstream timing survives the override: when a term settles, write its op to
your fragment then, not at the end. A workflow that loads this skill may set its
own beat — one that runs the conversation in rounds groups a round's ops into a
single fragment update — and its timing wins for that session. Nothing else
about the fragment changes.

If the user asks you to **consolidate** (fold accumulated fragments into the
base), use the `grill-consolidate` skill. Consolidation is the only pass that
mutates the base glossary: a deliberate single-writer maintenance step, never
something to do mid-session.

## ADR ids are clash-tolerant

Take the next ADR number naively — highest existing `NNNN` in the target
`docs/adr/`, plus one — and don't lock or hunt for gaps.
[ADR-FORMAT.md](./ADR-FORMAT.md) has the full rule, including what happens when
two parallel sessions land on the same number and how to cross-reference an ADR
so the link survives a renumber.

## This skill writes, it does not commit

The fragments and ADRs are yours to write. Committing them is not: a session
opened directly on this skill leaves the artifacts in the working tree and says
what it wrote. The workflow that composed this skill owns the commit. Don't commit here,
and don't ask to.
