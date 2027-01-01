---
name: land
description: "Land finished work in a repository that lands once (its merge policy is `ask`, or it has `.agents/skills/land`): an agent that did not write the change checks the whole branch, writes its PR, and merges it or asks for the go, as the merge policy says. Use when the work on a branch is built, when the user says to land it, or when they give the go for a PR that waits."
---

# land

A **landing** brings a whole feature to the default branch, once, in one PR.
The **lander** is the agent that does it, and it did not write the change:
the author reads the code they meant, and the lander reads the code that is
there. The **merge policy** decides if the lander merges, or asks the user for
the **go**, their yes to the merge. `merge-policy` prints it. With no such
command, or no answer from it, the policy is `ask`.

## Steps

1. **Check that the repository lands once**: its policy is `ask`, or it has
   `.agents/skills/land`. In any other repository, stop, and follow the
   Definition of done. Only a user who asks for a landing there by name
   changes that. When the user gave the go for a PR that waits, start at step
   7. Otherwise **take the role.** When you wrote no part of the change, you
   are the lander. When you wrote a part, start a fresh sub-agent as the
   lander, not a fork of you. Give it the worktree, the request in the user's
   own words, the decisions the user made, the checks you ran, and this file,
   to follow from step 2 to the end of step 6. Its report comes to you, so
   pass its question on to the user. With no way to start a sub-agent, land it
   yourself, write in the PR that its author checked it, and ask for the go
   under every policy. Done when one agent has the role.
2. **Read the whole change**, from the merge base with the default branch to
   `HEAD`, against the request. Write down what it can break. When a part
   [lands alone](#what-lands-alone) and the branch has more than that part,
   stop, and say how to split the branch. When the work has a branch in more
   than one repository, read [`SETS.md`](SETS.md) now. Done when each changed
   file belongs to the request, or is on your list of what nobody asked for.
3. **Bring the branch up to date.** With `ask`, always rebase onto the newest
   default branch. With another policy, rebase when git has a conflict, or
   when you judge that the newer commits can change the result of the checks.
   Solve a conflict when the intent of both sides is clear, and ask the user
   when it is not. A rebased branch needs a push with `--force-with-lease`,
   after step 4. When another
   person has commits on the branch, merge the default branch into it instead. Done when git can merge the branch with no conflict.
4. **Run the checks.** [Find them](#the-checks), run them on the last commit,
   and handle each failure [by its cause](#a-failed-check). When you change
   the code, run again each check that the change can affect. Done when each
   required check passed, or its failure is one that the table lets you name
   and leave. Then push that commit.
5. **Open the PR**, or update the one that exists. Write its body with the
   `pr` skill. Where you do not have that skill, say what changed, how to undo
   it, and what does not come back. The evidence names each required check
   with its result, each check you added, and what did not run and why. Then
   wait for the CI. A failure there goes through the same table. For each failure
   of the CI that the table lets you leave, give the body this line, all on one
   line. The done gate reads it, and a new commit needs a new one:
   ``Left red: `<check>` at <commit>: <link to the run or issue that proves it is flaky or known>``.
   It covers a check that failed or timed out. Start one again that was
   cancelled or did not start.
   Done when the body describes the last commit, and the
   CI is green on it, or the PR names each failure left, or says that the
   repository has no CI.
6. **Merge or ask**, by the policy:

   | Policy | The lander |
   |---|---|
   | `ask` | asks for the go |
   | `ask-on-any-risk` | merges when the verdict is "✅ rather safe", else asks |
   | `ask-on-big-risk` | merges when the 🚪 door and the 🔬 verification are green, else asks |

   Two rules come before the table. A PR that ends a feature toggle needs the
   go under every policy. When you changed product code in step 4, you are an
   author too, so after step 5 a fresh sub-agent judges the PR (the `debrief`
   skill, "Second judge"). When you cannot start one, the agent that started
   you starts it.

   To merge, use [the repository's method](#the-merge-method). To ask, give
   the PR, what changes for its users, what no check covered, each failure you
   left, and the first reason to look. End with `BLOCKED: <PR> — land it?`.
   The go is the user's answer to that question. Their earlier request to land
   the work starts a landing, and is no go. Done when the PR is merged, or the
   question is with the user.
7. **After the go**, any agent can finish, the author too. Look at the default
   branch again. With `ask`, when it moved, rebase, run the required checks
   again, push, and write their results in the PR. Wait until the CI is green,
   where there is one. A failure goes through the table, and when one is left
   that the user did not see, ask again. The go covers the change that the
   user saw, so a rebase with no conflict needs no new judge. When a conflict
   or a repair changes product code, a lander reads it and asks again. Wait
   for each review that the repository requires, then merge. Done when the PR
   is merged.

After the merge, the agent that made the worktree removes it, with its branch.
Where the repository has `scripts/keeper_status.py`, run its `last-good` after
the merge. When that commit is more than a day old, propose `/keep` to the
user in your report.

## The checks

Use the first of these that the repository has:

1. **`scripts/pick-checks`.** Run it. Each check it prints is required, also
   one that you are sure cannot fail. Add the checks that it cannot know, such
   as those of a screen that uses a changed component. For an `UNMAPPED` file,
   decide what covers it, and say so in the PR.
2. **`docs/verify.md`.** Its light check is required. Choose from its suites
   each one that can see what you wrote down in step 2, and say why.
3. **The CI file, the `Makefile` and `AGENTS.md`.** All of the PR's CI is
   required. Before the push, run the quick checks that these files name, so
   that the CI does not fail on a small mistake. With no CI, run every check
   that they name.

When no check covers a changed behaviour, add a test where the repository has
tests of that kind. Otherwise the PR says so.

What the repository's own rules require before a merge is required here too.
A status whose name starts with `local/` comes from `make local-check`: run
it when the last commit has no result of it.

## A failed check

First prove the cause. A flaky check passed and failed on the same commit. A
known failure also fails on the default branch, in a run that you can name.
Compare the tests that failed, not only the check: one check can hide a new
failure behind a known one. Then the new one is a failure of its own. Run a
flaky `local/` check again, because that can turn it green.

| Cause | Do |
|---|---|
| The test or the environment is wrong | repair it |
| The product is wrong, and the cause is clear | repair it. A small choice in the repair is yours: list it in the PR as a decision by the agent |
| The product is wrong, and the repair needs a new design | stop, and ask the user |
| Flaky or known, and the change does not touch what it tests | name it in the PR, and go on |
| Flaky or known, and the change touches what it tests | repair it by the rows above, or stop and ask the user |

A fault that you found by reading, and that no check shows, goes through the
same table when the change brought it. When the request does not say what the
product must do there, name the gap in the PR and in your question.

## What lands alone

Some changes cannot be taken back by a later repair. Each one lands in a PR of
its own, before the rest of the feature, after every check that the project
has:

- a migration of stored data,
- a change that deletes or rewrites the data of a user,
- a change of the protocol between programs that people update at different
  times.

The rest of the branch then continues on top of it.

## The merge method

`docs/verify.md` names it. Where it does not, use the method of the last PRs
that people merged in the repository, or squash when there is none. With "Rebase and merge", each commit
stays on the default branch, so first join each repair with the commit that it
repairs.
