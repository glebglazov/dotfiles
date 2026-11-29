function newrelic {
    # mise puts Ruby's bin first in interactive shells, and the newrelic_rpm
    # gem has a "newrelic" binstub there, so call the wrapper by its path.
    "$HOME/.local/bin/newrelic" "$@"
}
