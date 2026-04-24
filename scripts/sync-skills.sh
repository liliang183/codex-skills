#!/usr/bin/env bash

set -euo pipefail

update_existing=0
target_root=""
declare -a requested_skills=()

usage() {
  cat <<'EOF'
Usage:
  ./scripts/sync-skills.sh [--update-existing] [--skill name1,name2] [--target-root path]

Options:
  --update-existing   Replace already installed skills with the repo version.
  --skill             Sync only the named skills. Accepts comma-separated values.
  --target-root       Override the default install location (~/.codex/skills).
  -h, --help          Show this help message.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --update-existing)
      update_existing=1
      shift
      ;;
    --skill)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for --skill" >&2
        exit 1
      fi
      IFS=',' read -r -a chunk <<< "$2"
      for item in "${chunk[@]}"; do
        trimmed="${item#"${item%%[![:space:]]*}"}"
        trimmed="${trimmed%"${trimmed##*[![:space:]]}"}"
        [[ -n "$trimmed" ]] && requested_skills+=("$trimmed")
      done
      shift 2
      ;;
    --target-root)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for --target-root" >&2
        exit 1
      fi
      target_root="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target_root="${target_root:-${HOME}/.codex/skills}"
mkdir -p "$target_root"

declare -a repo_skills=()
while IFS= read -r skill_dir; do
  repo_skills+=("$(basename "$skill_dir")")
done < <(find "$repo_root" -mindepth 1 -maxdepth 1 -type d -exec test -f "{}/SKILL.md" \; -print | sort)

declare -a selected_skills=()
if [[ ${#requested_skills[@]} -eq 0 ]]; then
  selected_skills=("${repo_skills[@]}")
else
  for wanted in "${requested_skills[@]}"; do
    found=0
    for available in "${repo_skills[@]}"; do
      if [[ "$wanted" == "$available" ]]; then
        selected_skills+=("$wanted")
        found=1
        break
      fi
    done
    if [[ $found -eq 0 ]]; then
      echo "Skill not found in repo: $wanted" >&2
      exit 1
    fi
  done
fi

if [[ ${#selected_skills[@]} -eq 0 ]]; then
  echo "No skills selected for sync."
  exit 0
fi

installed_count=0
updated_count=0
skipped_count=0

for skill_name in "${selected_skills[@]}"; do
  source_dir="${repo_root}/${skill_name}"
  destination_dir="${target_root}/${skill_name}"

  if [[ ! -d "$destination_dir" ]]; then
    cp -R "$source_dir" "$destination_dir"
    echo "installed: ${skill_name}"
    installed_count=$((installed_count + 1))
    continue
  fi

  if [[ $update_existing -eq 0 ]]; then
    echo "skipped: ${skill_name}"
    skipped_count=$((skipped_count + 1))
    continue
  fi

  rm -rf "$destination_dir"
  cp -R "$source_dir" "$destination_dir"
  echo "updated: ${skill_name}"
  updated_count=$((updated_count + 1))
done

echo
echo "Summary:"
echo "  Installed: ${installed_count}"
echo "  Updated:   ${updated_count}"
echo "  Skipped:   ${skipped_count}"
