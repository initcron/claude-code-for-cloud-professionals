#!/usr/bin/env bash
# tools/new-scratch.sh: make a chapter's scratch folder for a verification run.
# Usage: new-scratch.sh chNN [-f]
# Creates ${CCBOOK_VERIFY:-~/ccbook-verify}/chNN with:
#   safe-env.sh, cc.sh, x.py      the harness (run sheets call ../cc.sh and ../x.py)
#   everything in chapters/chNN   prompts.md, fixtures, seeds (not the states/ folder)
#   one git repo per state         from chapters/chNN/states/<name>/ (see README), or
#                                  a full copy of kiranakart-infra if the chapter has none
# -f moves an existing chNN folder aside to chNN.old-<time>; nothing is deleted.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ch="${1:-}"; force="${2:-}"
[[ "$ch" =~ ^ch[0-9][0-9]$ ]] || { echo "usage: new-scratch.sh chNN [-f]" >&2; exit 64; }
src="$root/chapters/$ch"; repo="$root/kiranakart-infra"
[ -d "$src" ] || { echo "no such chapter folder: $src" >&2; exit 66; }
verify="${CCBOOK_VERIFY:-$HOME/ccbook-verify}"; dest="$verify/$ch"
if [ -e "$dest" ]; then
  [ "$force" = "-f" ] || { echo "$dest exists; use -f to move it aside" >&2; exit 73; }
  mv "$dest" "$dest.old-$(date +%Y%m%d-%H%M%S)"
fi
mkdir -p "$dest"
cp "$root/tools/safe-env.sh" "$root/tools/cc.sh" "$root/tools/x.py" "$dest/"

copy_tree() { # copy_tree <from> <to>, without Terraform working files
  mkdir -p "$2"
  tar --exclude='.terraform' --exclude='.terraform.lock.hcl' -C "$1" -cf - . | tar -C "$2" -xf -
}
safe_rel() { # refuse absolute paths and ..
  case "$1" in /*|*..*|"") echo "unsafe path in state file: $1" >&2; exit 65 ;; esac
}
commit() {
  ( cd "$1" && git init -q && git add -A && \
    git -c user.name=verify -c user.email=verify@example.invalid commit -qm "starting state for $ch ($(basename "$1"))" )
}

# Materials: everything in the chapter folder except states/.
for item in "$src"/* "$src"/.[!.]*; do
  [ -e "$item" ] || continue
  [ "$(basename "$item")" = "states" ] && continue
  cp -R "$item" "$dest/"
done

if [ -d "$src/states" ]; then
  for s in "$src"/states/*/; do
    name="$(basename "$s")"; out="$dest/$name"
    if [ -d "$s/tree" ]; then
      copy_tree "$s/tree" "$out"
    else
      if [ -f "$s/include.txt" ]; then
        mkdir -p "$out"
        while IFS= read -r p; do
          [ -z "$p" ] && continue; safe_rel "$p"
          mkdir -p "$out/$(dirname "$p")"
          if [ -d "$repo/$p" ]; then copy_tree "$repo/$p" "$out/$p"; else cp "$repo/$p" "$out/$p"; fi
        done < "$s/include.txt"
      else
        copy_tree "$repo" "$out"
      fi
      [ -d "$s/overlay" ] && copy_tree "$s/overlay" "$out"
      if [ -f "$s/remove.txt" ]; then
        while IFS= read -r p; do
          [ -z "$p" ] && continue; safe_rel "$p"
          rm -rf -- "${out:?}/$p"
        done < "$s/remove.txt"
      fi
    fi
    commit "$out"
    echo "state: $out"
  done
else
  copy_tree "$repo" "$dest/kiranakart-infra"
  commit "$dest/kiranakart-infra"
  echo "state: $dest/kiranakart-infra"
fi
echo "ready: $dest   (next: cd $dest && cat prompts.md)"
