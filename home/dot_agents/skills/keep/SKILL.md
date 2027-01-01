---
name: keep
description: "Only when the user types /keep. Check the whole default branch, repair what is red, and mark the commit that is good to ship."
disable-model-invocation: true
---

# keep

A landing runs only the checks that its change needs. So the default branch
can be red for a time. The **keeper** runs everything, finds what the landings
missed, and brings the branch back to green. A **good commit** is one where
the **full run** passed, and only a good commit ships.

The repository tells which full run it has:

- **The CI**: the merge policy is `ask` (`merge-policy` prints it). The full
  run is the CI of the default branch. Read its result. Write
  no status and no issue, because the branch belongs to a team that did not
  ask for them.
- **Its own**: the policy is another one, `docs/verify.md` has a "Full run"
  section, and `scripts/keeper_status.py` exists. You start the run, and the
  script shows its result to everybody as the commit status `good-to-ship`.

With neither, stop, and tell the user that this repository has no full run.

## Steps

1. **Claim the run.** With its own full run, fetch, make a worktree on the
   newest commit of the default branch, and run
   `python3 -I scripts/keeper_status.py claim` in it. When another run has the
   claim, tell the user who and since when, and stop. With the CI, take the
   newest commit of the default branch where the test jobs ran to their end.
   Checks by bots and skipped jobs are no tests. Say in the report which newer
   commits have no result. When none of the last 20 commits has one, tell the
   user that this CI does not test the default branch, and stop. Done when you
   have one commit, and the claim where there is one.
2. **Do the full run** in that worktree, with
   `python3 -I scripts/keeper_status.py claim -- <the full run command>`. A
   claim ends after an hour, and this form renews it until the command ends.
   With the CI, read each job. Done when every suite has a result: passed,
   failed, or did not run and why. A suite that did not run is not a pass.
   In your own full run, find out why and run it again, and treat it as red
   when it still does not run. With the CI, only report it.
3. **When all passed**, run `python3 -I scripts/keeper_status.py good
   <commit>`, close the issue of the last red run when this run shows that all
   in it is repaired, and go to step 6. With the CI, only go to step 6.
4. **When something is red**, list each failure in one issue, new or already
   open, and run `python3 -I scripts/keeper_status.py red <commit> <issue>`.
   With the CI, the list goes in your report, and you make a worktree only
   when a cause needs a local run. Then find the cause of each: the test, the
   environment, or the landing that brought it. For a landing, test the commits
   between the last good commit and this one. With no good commit yet, prove
   only whether the newest landing brought it. Done when each failure has a
   cause that you proved with a run.
5. **Bring it back to green.** Each repair and each revert lands with the
   `land` skill, so the merge policy decides about it too. In a repository
   that does not land once, it goes by the Definition of done.
   - Repair first. When no picked check covered the fault, correct the map of
     `scripts/pick-checks`, where there is one, in the same landing.
   - Revert the landing after two repairs that failed, by you or by others, or
     when a repair needs a new design. A repair failed when the fault
     it was for is still red in the full run. The revert takes those repairs
     out too. This comes before the rule of `land` to stop for a new design.
   - Ask the user when the repair changes what the product is meant to do. The
     issue, or your report with the CI, then has the cause, the options and
     what you measured.
   - Leave the revert to the author when the landing changed stored data or
     later work builds on it. Tell the user what to ask the author: the user
     writes to people, you do not.

   Then do the full run again from step 1, on the new commit. Done when a full
   run passed, or each failure left waits for a person. When a repair waits for
   the go, say that `/keep` is due again after the merge.
6. **Report** the last good commit and its age, what was red and which landing
   brought it, what you repaired or reverted, and what waits for whom. Remove
   the worktree you made, unless a PR from it still waits.
