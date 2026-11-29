# Runs a command with every vakhter:// env var filled with the gateway token,
# and its HTTPS sent through vakhter, so the command never holds a real secret.
# vakhter execs the command, so a wrapper function of the same name does not
# recurse into itself.
function __vakhter_run {
    if (( $+commands[vakhter] )); then
        vakhter run -- "$@"
    else
        command "$@"
    fi
}
