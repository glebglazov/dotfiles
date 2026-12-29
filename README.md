# github.com/glebglazov/dotfiles

Install dotfiles via:

	chezmoi init glebglazov

Documentation for chezmoi.io can be found [here](https://chezmoi.io/)

## Set up a new Mac

Do these steps in this order.

1. Set the computer name. `.chezmoi.toml.tmpl` reads it to find a work or a
   personal Mac:

       sudo scutil --set ComputerName macbook-m5p-gleb

2. Install Homebrew, the 1Password app and the 1Password CLI:

       brew install --cask 1password 1password/tap/1password-cli

3. In the 1Password app, sign in to the personal and the work account. In
   Settings → Developer, turn on **Integrate with 1Password CLI** and **Use the
   SSH agent**. In Settings → Security, turn on **Unlock using Touch ID**.

4. In System Settings → Privacy & Security → Full Disk Access, turn on your
   terminal app, then quit it and open it again. Without this access, `op`
   cannot read the settings of the 1Password app, and `op account list` is
   empty. Make sure that `op` sees the personal account:

       op account get --account ACU5EGZ7SNDWLK6DFFGDAWBZOI

5. Clone the dotfiles and apply them. The private submodule clones over SSH.
   chezmoi writes no private SSH key to disk, so use the 1Password SSH agent:

       export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
       chezmoi init --apply glebglazov

   From a clone of this repository, `./install.sh` does the same, and uses
   the 1Password SSH agent when no other agent has a key.

6. Start Tailscale and sign in to the tailnet:

       sudo brew services start tailscale
       tailscale up

7. Open a new shell and apply again. On a work Mac, the apply builds vakhter and
   runs `sudo vakhter setup`, which asks for Touch ID and the passkey on your
   phone:

       chezmoi apply

   When the setup of vakhter fails, the rest of the apply still completes, and
   the next apply tries again. Until vakhter runs, `gh` uses its own login
   (`gh auth login`), and the apply does not install `k-goto`.

8. On a work Mac, add the new gateway's key to
   `home/literal_private/vakhter-policy/gateways.yaml`. `vakhter status` shows
   it as `gateway key`.

Until vakhter runs, and on a Mac that has no vakhter, git over SSH and commit
signatures use the 1Password SSH agent. `.zshenv` selects it.
