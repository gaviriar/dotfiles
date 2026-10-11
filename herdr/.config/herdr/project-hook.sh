#!/bin/sh
#
# Runs a project's own Herdr hook, .herdr/<name>.sh at the root of the focused pane's
# checkout, so project-specific status and commands stay in the project's repo.
#
#   project-hook.sh status    tab-bar status; prints nothing outside a hooked project
#   project-hook.sh test      the project's tests, bound to a popup
#
# Tab-bar hooks run by themselves every few seconds, so only repos listed in
# ~/.config/herdr/trusted-projects run: one main-checkout path per line, which also
# covers that repo's worktrees. The list is machine-local and not tracked.

name=$1
trusted="$HOME/.config/herdr/trusted-projects"

cd "${HERDR_ACTIVE_PANE_CWD:-.}" 2>/dev/null || exit 0
root=$(git rev-parse --show-superproject-working-tree --show-toplevel 2>/dev/null | head -n 1)
hook="$root/.herdr/$name.sh"
if [ -z "$root" ] || [ ! -x "$hook" ]; then
    [ "$name" = status ] || echo "no .herdr/$name.sh in ${root:-$PWD}"
    exit 0
fi

# Every worktree shares the main checkout's .git, so trust is per repo.
main=$(dirname "$(git -C "$root" rev-parse --path-format=absolute --git-common-dir)")
if ! grep -qxF "$main" "$trusted" 2>/dev/null; then
    [ "$name" = status ] || echo "$main is not in $trusted"
    exit 0
fi

cd "$root" && exec "$hook"
