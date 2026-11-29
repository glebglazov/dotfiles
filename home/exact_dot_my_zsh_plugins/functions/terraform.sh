function terraform {
    # By path: in interactive shells mise puts tofu's own folder before
    # ~/.local/bin, and the wrapper adds vakhter run after op-cache.
    __op_run "$HOME/.local/bin/tofu" "$@"
}
