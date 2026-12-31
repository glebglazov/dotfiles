---
name: keep
description: "Check the whole default branch, repair what is red, and mark the commit that is good to ship."
disable-model-invocation: true
---

# keep

A landing runs only the checks that its change needs. So the default branch
can be red for a time. The **keeper** runs everything, finds what the landings
missed, and brings the branch back to green. A **good commit** is one where
the **full run** passed, and only a good commit ships.

The repository tells which full run it has:

- **Its own**: `docs/verify.md` has a "Full run" section. You start it, and
  `scripts/keeper_status.py` shows its result to everybody as the commit
  status `keeper`.
- **The CI**: there is no such section. The full run is the CI of the default
  branch. Read its result. Write no status and no issue, because the branch
  belongs to a team that did not ask for them.

## Steps

1. **Claim the run.** With its own full run, run
   `scripts/keeper_status.py claim` on the newest commit of the default
   branch. When another run holds the claim, tell the user who and since when,
   and stop. Run the claim again during long work, so that it stays yours.
   With the CI, take the newest commit whose CI finished. Done when you have
   one commit, and the claim where there is one.
2. **Do the full run** on that commit, in a worktree of its own. With the CI,
   read each job. Done when every suite has a result: passed, failed, or did
   not run and why. A suite that did not run is not a pass.
3. **When all passed**, run `scripts/keeper_status.py good <commit>`, and go to
   step 6. With the CI, only go to step 6.
4. **When something is red**, list each failure in one issue, new or already
   open, and run `scripts/keeper_status.py red <commit> <issue>`. With the CI,
   the list goes in your report. Then find the cause of each: the test, the
   environment, or the landing that brought it. For a landing, test the
   commits between the last good commit and this one. Done when each failure
   has a cause that you proved with a run.
5. **Bring it back to green.** Each repair and each revert lands with the
   `land` skill, so the merge policy decides about it too. In a repository
   that does not land once, it gets a PR by the Definition of done.
   - Repair first. When no picked check covered the fault, correct the map of
     `scripts/pick-checks` in the same landing.
   - Revert the landing after two repairs that failed, or when a repair needs
     a new design.
   - Ask the author, in place of the revert, when the landing changed stored
     data or later work builds on it.

   Then do the full run again from step 1, on the new commit. Done when a full
   run passed, or each failure left waits for a person.
6. **Report** the last good commit and its age, what was red and which landing
   brought it, what you repaired or reverted, and what waits for whom. Remove
   the worktree.
