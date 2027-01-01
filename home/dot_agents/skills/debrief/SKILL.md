---
name: debrief
description: "Use when writing a debrief, or when the user asks what was done in a commit, branch or session, and why, or whether the work matches what was asked. An HTML page delivered through Lavish, before a review or a merge. Start it before you read the code: its first step does the research."
---

# debrief

A **debrief** is a page that shows what was done, why, and the evidence,
compared with **what was asked**: the source the work answers to. That is
the brief of the work, a planning page and its decided answers, a request in
chat ("implement X"), or, for work with none of them, its commit messages and
PR body. This skill finds what
was asked and the evidence. The core, `~/.agents/docs/pages/core.md`, defines
a page and has the steps that write, check and deliver it.

Write the debrief in English so reviewers can read it without the original
conversation. Translate any conversation excerpts you include and label
translated quotations. Preserve code, commands and identifiers exactly.

## Steps

1. **Find what was asked.** Look in this order, and use every source that
   exists: the brief of this work, in this conversation or in the Lavish
   folder (the page whose header starts with "Brief"), with its `#changes`;
   when there is no brief, the planning page of this work with its decided
   answers; the user's request in this conversation; the commit messages and
   the PR body. Split it into **asked items**: each decision, requirement and
   claim, with the ID it has (D1…) or a new one (A1…), and its source. With
   a brief, the asked items are its agreed items that this work covers, and
   a `you` line in its `#changes` is the human's approval of that change.
   Done when every asked item has an ID and a source.
2. **Collect the evidence.** Read the whole diff of the work and the
   project's `GLOSSARY.md` or `CONTEXT.md`. Find the tests that ran in this
   conversation and their output; when none ran, run the tests that cover the
   change, and say on the page which ran. For each asked item, write what the
   code does now, with `file:line`, and its status: done, done differently
   (with the reason, from the commit, the conversation or the code), or not
   done. List what the diff does that no item asked. From the repository,
   run `scripts/merge-signals` from this skill's directory (`--base <ref>`
   when the work does not merge into the default branch), and make the
   [merge assessment](#merge-assessment) of the change. Done when every
   asked item has a status and evidence, every changed file is under an item
   or in the list of what no item asked, and the merge assessment has every
   axis and the verdict.
3. **Plan the sections.** Read `~/.agents/docs/pages/core.md` in full. Answer
   first: did the work do what was asked, and what differs. Then one section
   per layer: what was asked against the result, as a table of asked items,
   each with the words of its source quoted, its status and `file:line`; each
   difference, with its reason; the evidence; what no item asked; the options
   not taken, and why; the glossary and ADR changes; how to roll the work
   back, and what does not come back; whether the change is rather safe to
   merge: the merge assessment, with a table of every merge signal and axis,
   each marked **measured** (from the script) or **judged** (from your
   reading). Error detection goes in that table as a judged row: would a
   failure in production be noticed, and does the diff swallow an error. When
   the work is not the user's own, give the signals and the axes, and leave
   out the verdict. With a brief, link it at the top and leave its model to
   it: show an abstraction or a flow only where the code differs from the
   brief, and say "as in the brief" where it does not. Write 2–3
   prediction questions about what changed, the ones a reviewer must answer
   before a merge. Done when each
   section has one claim as its heading and one view from the core's Views,
   and each prediction question has the section that answers it.
4. **Write, check and deliver.** Do the core's steps in order, each to its own
   Done. Give the fact check the diff and the source of each asked item. The
   page ends with what is not done and the follow-ups, and Check yourself
   comes right before it. Done when the core's Deliver step is done.

## Merge assessment

The **merge assessment** says whether the change is rather safe to merge. The
change is the commits from the merge base with the default branch to `HEAD`:
what becomes the PR, whether or not the PR exists yet. Uncommitted work is not
part of it. It has these axes and a verdict. Fill each axis from the **merge signals**, the JSON of
`scripts/merge-signals`, first, and judge only what the signals cannot give.

- 🧱 **Kind:** `🧱 structural` or `🎯 behavioural`, as the global `AGENTS.md`
  defines them. A PR that lands a whole feature gets its kind from its
  commits: `🎯 behavioural` when one of them is. Red when one change, as
  defined there, is both: a structural change whose test assertions changed,
  or a behavioural change with a tidying that the behaviour does not need. For
  a structural change, verification is the tests that pass before and after
  with the same assertions.
- 🚪 **Door:** `one-way` or `two-way`. You can walk back through a two-way
  door, but not a one-way door. Destructive actions and hard-to-reverse
  decisions are one-way. A migration is one-way, unless you proved that the
  build before it still works on the changed data; the ↩️ line then says so.
- 💥 **Blast radius:** one or two words for the scope of the impact, such as
  layout, consumers, deploy, data. Consider every way the change reaches
  users and other code. The diff size informs it, and is never red by
  itself.
- 🔒 **Security:** `none`, or what the change touches: authentication,
  secrets, personal data, permissions. `auth`, `secrets` and `payments`
  paths in the signals go here.
- 🔬 **Verification:** `verified` when evidence covers each changed
  behaviour: a screenshot for a visual change, test or command output for
  the rest. Otherwise name the gap: a behaviour with no evidence, a failing
  or pending CI check, or the changed lines the coverage report shows as
  uncovered. A test that should cover a behaviour and did not run is a gap.
  In a landing (the `land-on-main` skill), each required check passed, or its failure
  is one that the skill's table lets the lander name and leave, with the run
  that proves it. The PR names what did not run: a suite that cannot see the
  change is no gap.
  With checks `no-pr` or `none`, the evidence alone decides. For a change
  behind a toggle that is off, the changed behaviour is the off state: prove
  that nothing changes there. What only the user's use of the new path can
  prove is no gap yet; it is one for the PR that turns the feature on.
- ⚠️ **High-risk item:** only when the change touches one, such as a change
  to a UX flow, a migration or the connect path. Each other `sensitive` path
  in the signals is one, unless you name why it is not.
- 🎚 **Toggle:** only when the change is behind one: `off by default:
  <setting>`, or `on for everybody: <setting>` in the PR that ends the toggle.
  It is a fact and never red. The done gate reads the second form, and leaves
  that merge to the human.
- ↩️ **Reversible:** when a revert undoes all of the change. Otherwise, how
  to undo it, and what does not come back.

The verdict is a gate, not an average: one red input outweighs every green
one.

```text
reasons = each red axis
        + each asked item "not done", or "done differently" with no approval
          from the human
if no reasons  → ✅ rather safe
else           → 👀 look first: <the first reason, in a few words>
```

The verdict describes the change. Who merges it follows from the merge policy,
in step 6 of the `land-on-main` skill, or step 5 of the Definition of done where the
repository has a PR for each part. With `ask-on-big-risk`, a "👀 look first"
can merge without the human. Its Merge line keeps the verdict and adds why:
`**Merge:** 👀 look first: <reason>. Merged on green: two-way door, verified.`

## Second judge

Where `merge-policy` prints `ask-on-any-risk`, an agent that did not write the
change confirms a "✅ rather safe" before the merge. A "👀 look first" goes to
the human as it is.

In a landing, the lander is that agent: it makes the merge assessment itself
and writes the "judged by" part with the head commit. When it changed product
code, it is an author too, and under every policy the steps below get another
judge.

1. **Start the judge** when the PR is open and its checks are green, or a
   landing names each one that it leaves red. Use a
   fresh sub-agent, because a fork of you has already made up its mind. Give
   it the PR URL, the worktree, the user's request in the user's words, and
   this task:

   > Read `~/.agents/skills/debrief/SKILL.md` and make the Merge assessment of
   > this PR from the diff. Read the PR body last, and check each claim in it
   > against the code or a run. Leave every file and the PR as they are.
   > Return each axis with its reason, the verdict, and the commit you read.

2. **Write its result** into the PR body. Its axes and its verdict replace
   yours, also where you disagree. A "✅ rather safe" names the commit:
   `**Merge:** ✅ rather safe · judged by a second agent at <short sha>`.
3. **After each new push**, a new judge reads the new commit. This includes a
   push that closes a gap the judge found.

Done when the Merge line has the judge's verdict on the head commit. With no
way to start a sub-agent, the PR waits for the human, as with `ask`.
