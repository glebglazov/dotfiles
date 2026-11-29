function newrelic {
    # As RTX prepends path and newrelic_rpm gem has a binstub of "newrelic" in bin/ path
    # I've decided to use direct alias to target homebrew folder
    NEW_RELIC_API_KEY="vakhter://newrelic#prod" __vakhter_run $BREW_PREFIX/newrelic-cli/bin/newrelic "$@"
}
