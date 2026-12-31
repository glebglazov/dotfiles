---
name: brief
description: "Use when the user asks for a brief, or asks to see the agreed solution, its core abstractions or its flows before the code. 'Build it' asks for the code itself. A page of the solution we agreed, with its decisions, core abstractions and flows, which the user confirms before the work. An HTML page delivered through Lavish. Start it before you look for the planning page or read the code: its first step finds them."
---

# brief

A **brief** is a page that shows the solution we agreed, before any code of
it exists: what is true at the end, each decision, the core abstractions that
carry the decisions, and the flows through them. The planning page asks
"which one?"; the brief says "this one, and this is how it is built". The
debrief later checks the work against it. This skill finds what was agreed
and designs the shape of the code. The core, `~/.agents/docs/pages/core.md`,
defines a page and has the steps that write, check and deliver it.

A brief holds only what was agreed. The options not chosen, the
recommendations not answered and the analysis stay on the planning page,
which the brief links.

## Steps

1. **Find what was agreed.** Use every source that exists: the planning page
   of this work, in this conversation or in the Lavish folder, with its
   decided answers; what we agreed in chat after it; the `## Plan` of the
   work's Task. Split it into **agreed items**: each decision and
   requirement, with the ID it has (D1…) or a new one (A1…), its date and its
   source. A later answer in chat replaces the page's answer for the same ID.
   Done when every agreed item has an ID, a date and a source, and every
   question still open is listed for [Not decided](#parts).
2. **Design the shape of the code.** Read the code the change touches and the
   project's `GLOSSARY.md` or `CONTEXT.md`. Write the **core abstractions**:
   each new or changed type, schema, signature, message and module boundary,
   with its real name and file, and one line on what it is for, without
   bodies. Write the **flows**: each runtime path that the change adds or
   changes, before and after, with its failure path. Give each agreed item
   the abstraction, flow or part of the work where it **lands**. A choice
   the design needs and no agreed item settles is an open decision: put it
   under Not decided with your recommendation. Done when every agreed item
   lands somewhere, every abstraction names its file, and every flow has its
   failure path.
3. **Plan the sections.** Read `~/.agents/docs/pages/core.md` in full. Put
   the [parts](#parts) in their order, each as a section with one claim as
   its heading and one view. Write 2–3 prediction questions about the
   abstractions and the flows: what the reader must predict to know the
   diff before it exists. Done when each part has its section and view, and
   each prediction question has the section that answers it.
4. **Write, check and deliver.** Do the core's steps in order, each to its
   own Done. Give the fact check the code, the planning page and the chat
   answers. Check yourself comes right before Not decided. Name the file
   `<slug>-brief.html`, start its header with "Brief", and link it from the
   planning page's top. When the work has a Task, add the brief to the
   Artifacts of its `## Plan`. Done when the core's Deliver step is done.
5. **Stop for the confirmation.** End the turn with
   `BLOCKED: brief — confirm it or mark it up`. Each answer that changes an
   agreed item goes into the page as the item's new text and date, until the
   human confirms. The work starts after the confirmation.

## Parts

In this order:

1. **End state.** What is true when the work is done, and how big the work
   is, in 2–3 sentences. This is the page's answer first.
2. **Decisions.** A table of the agreed items: ID, the item as agreed, its
   date and source, and where it lands, linked to that section.
3. **Core abstractions.** A code view in the shape of the change, from step 2.
4. **Flows.** One diagram for each flow: a sequence, state or relation
   diagram, before and after, with the failure path.
5. **The work.** One short table: the parts in the order of the work (the
   `propose` skill), the PR that each one lands in, with their owners when
   they are not the human. Rollout steps with their checks, and risks with
   rollback, only when the order of deploys matters.
6. **Not decided.** The small open questions with your recommendation, and
   the facts not yet checked, each with its label.
7. **Changes.** A `<section id="changes">`, empty until the work changes
   something. See [Changes](#changes).

## Changes

After the confirmation, the agreed items stay as they were confirmed. When
the work changes one, or adds one, append a dated line to `#changes`: the
ID, what changed, who made the change, `you` or `agent`, and for `agent` the
reason. The debrief shows a `you` change as approved, and an `agent` change
as a reason for "look first".
