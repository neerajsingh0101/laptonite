# Upgrade the GitHub CLI (gh) in the background, at most once every 24 hours.
#
# bin/setup installs gh with Homebrew and runs `brew upgrade`, but only when
# someone re-runs bin/setup. The daily laptonite auto-update pulls this repo
# and does not re-run bin/setup, so without this gh stays on whatever version
# it had at the last setup, and newer gh features (such as `--attach` on
# `gh issue create`) never arrive. gh's own "new release" notice is easy to
# miss, since it only shows when gh runs in an interactive terminal.
#
# Sourced from zshrc after `brew shellenv`, so HOMEBREW_PREFIX is set.
_laptonite_upgrade_gh() {
  local stamp="$HOME/.laptonite_gh_upgrade"
  local now=$(date +%s)
  local last=0

  if [[ -f "$stamp" ]]; then
    last=$(cat "$stamp")
  fi

  (( (now - last) >= 86400 )) || return

  # Skip when Homebrew is missing or this macOS account cannot write to it
  # (another account on the Mac owns it). bin/setup skips Homebrew for the
  # same reason, using the same check.
  command -v brew >/dev/null || return
  [[ -n "$HOMEBREW_PREFIX" && -w "$HOMEBREW_PREFIX" && -w "$HOMEBREW_PREFIX/Library" ]] || return

  # Record the attempt before starting it, so opening several terminals at
  # once starts one upgrade, not one per terminal. A failed upgrade (no
  # network, for example) is tried again 24 hours later.
  echo "$now" > "$stamp"

  # `&!` runs the upgrade in the background and detaches it, so opening a
  # terminal does not wait for it and zsh prints no job number. The output
  # goes to a log that each run overwrites. gh installed some other way than
  # Homebrew is left alone.
  (
    brew list --versions gh >/dev/null &&
      brew upgrade gh
  ) > "$HOME/.laptonite_gh_upgrade.log" 2>&1 &!
}
_laptonite_upgrade_gh
