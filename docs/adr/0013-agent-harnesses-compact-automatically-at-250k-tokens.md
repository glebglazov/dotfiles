# Agent harnesses compact automatically at 250k tokens

When an agent harness can compact its context automatically, I turn that on
and set it to compact at 250k tokens. The first implementations of
auto-compaction did not work well, so I did not use them. The current
implementations work well, so I use them in each harness that has one.

## Consequences

Claude Code compacts at `autoCompactWindow` minus a 20k summary buffer, so
the setting is `270000`, not `250000`. `/autocompact` saves a window per
model, and that window overrides the top-level one. The settings script
removes these per-model windows, so a `/autocompact` change stays only until
the next `chezmoi apply`.

Codex uses `model_auto_compact_token_limit = 250000`. That setting is the
token count itself, with no buffer to subtract.

When I add a harness, I give it the same limit if it has the setting.
