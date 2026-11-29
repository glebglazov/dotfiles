# An ADR lives in the repository that matches its visibility

This repository is public on GitHub. Its private half is the
`home/literal_private` submodule (`dotfiles-private`). An ADR goes where its
setting goes. An ADR about a setting in this repository goes in `docs/adr/`
here. An ADR that names or configures a private setting goes in
`home/literal_private/docs/adr/`, because the reason for a private setting can
show what the setting keeps private. Each directory has its own number
sequence.

## Consequences

`home/literal_private` renders to `~/private`, so `.chezmoiignore.tmpl`
ignores `private/docs`. The private ADRs stay in the source and do not render
into the home directory.
