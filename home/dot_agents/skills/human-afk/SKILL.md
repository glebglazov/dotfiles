---
name: human-afk
description: Gleb is AFK, away from the keyboard. Finish the work alone, then hand off only what waits for him to a parked agent. Use when told "human AFK" or that Gleb is AFK or away.
---

# Human AFK

Gleb is away for hours and answers nothing until he returns. From now on you
work alone, and every turn ends on a statement, never on a question. A
**gate** is an action that waits for Gleb. **Waits for Gleb** is your list of
gates, each with the evidence he needs to decide it.

1. **Tell your helpers.** Write down the time. Let each sub-agent you started
   finish, or stop it. For each helper Pane you started (`muxify agent list`
   shows its Status), type this line into it when its Status is `done`, or
   `blocked` on a question in its conversation:

   > Gleb is AFK since <time>. Finish your task alone. Record what needs him;
   > do not wait for him.

   A helper that shows a permission prompt goes into Waits for Gleb with its
   Pane id; typed keys can answer the prompt. Done when every helper is told
   or recorded.

2. **Work alone.** Continue the current task within its existing
   authorization.
   - Safe alone: read, research, run tests and builds; edit files in the
     task's working tree; each step of the Definition of done in the global
     `AGENTS.md` that the task's request and its merge policy cover (commit,
     push the task branch, open its PR, and merge it where the policy is
     `ask-on-any-risk`); start, stop and answer your own helpers; change the plan
     inside the recorded goal.
   - Gates: a merge that the merge policy leaves to Gleb, deploy, publish;
     a push or a commit that the Definition of done does not cover; delete or overwrite
     what this task did not make; any message to a person (Slack, mail, PR or
     Jira comment, Todoist); any question or design choice the task does not
     settle; new scope; a permission bypass.

   At a gate, add it to Waits for Gleb and go on with the next safe step.
   Done when the goal is done, or every step left is a gate.

3. **Choose the ending.** When the goal is done and Waits for Gleb is empty,
   go to step 5: nothing needs a handoff. Otherwise do step 4.

4. **Park a recipient.** A fresh agent continues when Gleb returns. It reads
   nothing until then: after hours away the prompt cache has expired, so
   anything read now is billed again when he writes.
   1. Stop every writer of yours: no sub-agent or background command changes
      files from now on.
   2. Invoke **handoff** for "continue after Gleb answers Waits for Gleb", and
      save its document in a unique OS temporary directory. Include the
      absolute working directory, branch, uncommitted work, running processes
      and this section:

      ```markdown
      ## Gleb was AFK
      - Away since: <date and time>
      - Goal: <one sentence>
      - Done while away: <what, and how it was checked>
      - Waits for Gleb: <each gate, with its evidence>
      - Helpers: <Pane id, task, last Status>
      - Next step after Gleb answers: <one sentence>
      ```

   3. Write a session name of three to six words for the next task. Choose an
      absent acknowledgement-file path beside the handoff.
   4. Invoke **spawn-agent** with the current harness and directory, the
      session name, `$TMUX_PANE` as the target, and the permission mode of
      this session. A bypass flag stays off. Give it this prompt, with
      absolute paths:

      > Gleb is away. Your one action now: write <acknowledgement-file> with
      > the handoff path <handoff-file> and the working directory
      > <directory>. Then reply "Parked" and end your turn. When Gleb next
      > writes, read <handoff-file> and the repository instructions first,
      > then continue from its "Next step after Gleb answers".

      Where spawn-agent would ask (unknown harness, no target pane), stop and
      put the problem in your last message.
   5. Within two minutes, check that the acknowledgement names the handoff
      path and that the recipient's Pane shows "Parked" with no startup
      error. If either check fails, report the transfer as unconfirmed with
      the Pane id and paths, and start no second recipient.

5. **Report.** Write your last message under the heading
   `While you were away`, so Gleb and Unii can find it later:
   - what you did, and how you checked it;
   - Waits for Gleb, each gate with its evidence;
   - after step 4: the recipient's Pane id and the handoff path.

   Then end your turn.
