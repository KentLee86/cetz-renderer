#!/usr/bin/env sh
set -eu

mode="prompt"
assume_yes=0
dry_run=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --mode)
      mode="${2:-}"
      shift 2
      ;;
    --yes|-y)
      assume_yes=1
      shift
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Usage: $0 [--mode symlink|copy] [--yes] [--dry-run]" >&2
      exit 2
      ;;
  esac
done

case "$mode" in
  prompt|symlink|copy) ;;
  *) echo "Invalid mode: $mode" >&2; exit 2 ;;
esac

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
source_dir="$repo_root/skills/cetz-renderer"

if [ ! -f "$source_dir/SKILL.md" ]; then
  echo "Skill source not found: $source_dir" >&2
  exit 1
fi

ask() {
  prompt=$1
  default=$2
  if [ "$assume_yes" -eq 1 ]; then return 0; fi
  if [ "$default" = "yes" ]; then suffix='[Y/n]'; else suffix='[y/N]'; fi
  printf '%s %s ' "$prompt" "$suffix"
  IFS= read -r answer
  if [ -z "$answer" ]; then [ "$default" = "yes" ]; return; fi
  case "$answer" in y|Y|yes|YES|Yes) return 0 ;; *) return 1 ;; esac
}

version_ge() {
  awk -v actual="$1" -v required="$2" 'BEGIN {
    split(actual, a, "."); split(required, r, ".");
    for (i = 1; i <= 3; i++) {
      if ((a[i] + 0) > (r[i] + 0)) exit 0;
      if ((a[i] + 0) < (r[i] + 0)) exit 1;
    }
    exit 0;
  }'
}

if [ "$mode" = "prompt" ]; then
  printf 'Installation method: symbolic link (recommended) or copy? [L/c] '
  IFS= read -r answer
  case "$answer" in c|C|copy|COPY|Copy) mode="copy" ;; *) mode="symlink" ;; esac
fi

echo "Canonical skill: $source_dir"
echo "Method: $mode"

install_target() {
  label=$1
  target=$2
  default=$3
  target_mode=$mode

  if ! ask "Install for $label?" "$default"; then
    echo "SKIP $label"
    return
  fi

  if [ "$label" = "Claude Code (.claude)" ] && [ "$target_mode" = "symlink" ] && command -v claude >/dev/null 2>&1; then
    claude_version=$(claude --version 2>/dev/null | sed -n 's/[^0-9]*\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' | head -n 1)
    if [ -n "$claude_version" ] && ! version_ge "$claude_version" "2.1.203"; then
      echo "Claude Code $claude_version predates official skill symlink support (2.1.203)." >&2
      if ask "Use copy mode for Claude Code?" "yes"; then target_mode="copy"; fi
    fi
  fi

  if [ -e "$target" ] || [ -L "$target" ]; then
    resolved_target=$(CDPATH= cd -- "$target" 2>/dev/null && pwd -P || true)
    resolved_source=$(CDPATH= cd -- "$source_dir" && pwd -P)
    if [ "$resolved_target" = "$resolved_source" ]; then
      echo "OK   $target already points to the canonical skill"
      return
    fi
    if ! ask "Target exists. Replace only this target: $target?" "no"; then
      echo "SKIP existing target $target"
      return
    fi
    if [ "$dry_run" -eq 1 ]; then
      echo "DRY  remove $target"
    else
      rm -rf -- "$target"
    fi
  fi

  if [ "$dry_run" -eq 1 ]; then
    echo "DRY  create $target using $target_mode"
    return
  fi

  parent=$(dirname -- "$target")
  mkdir -p -- "$parent"
  if [ "$target_mode" = "copy" ]; then
    cp -R -- "$source_dir" "$target"
  else
    if ! ln -s ../../skills/cetz-renderer "$target"; then
      echo "Symbolic link failed for $label." >&2
      if ask "Fall back to a copy for this target?" "yes"; then
        cp -R -- "$source_dir" "$target"
      else
        exit 1
      fi
    fi
  fi

  if [ ! -f "$target/SKILL.md" ]; then
    echo "Installation verification failed: $target" >&2
    exit 1
  fi
  echo "OK   $target"
}

install_target "Codex and universal Agent Skills (.agents)" "$repo_root/.agents/skills/cetz-renderer" yes
install_target "Claude Code (.claude)" "$repo_root/.claude/skills/cetz-renderer" yes
install_target "Pi (.pi)" "$repo_root/.pi/skills/cetz-renderer" no
install_target "OpenHands (.openhands)" "$repo_root/.openhands/skills/cetz-renderer" no

echo "Done. Restart an agent if it does not detect the skill automatically."
