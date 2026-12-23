#!/usr/bin/env bash
# Clone upstream repositories for selected layers listed in repos.yaml.
# Usage:
#   bash scripts/bootstrap.sh --layers 01-visual-office,04-operations [--include-optional] [--dry-run]
#   bash scripts/bootstrap.sh --layers all [--include-optional] [--dry-run]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
YAML_PATH="$REPO_ROOT/repos.yaml"
DEST="vendor"
LAYERS=""
INCLUDE_OPTIONAL=0
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: scripts/bootstrap.sh --layers <layer[,layer...]|all> [options]

Options:
  --layers, -l <list>   Layers to clone, comma separated, or "all" (required)
  --dest <dir>          Clone destination, relative to repo root (default: vendor)
  --include-optional    Also clone optional-runtime repositories
  --dry-run             Print git commands without running them
  -h, --help            Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --layers|-l)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for $1" >&2
        exit 2
      fi
      LAYERS="$2"
      shift 2
      ;;
    --layers=*)
      LAYERS="${1#*=}"
      shift
      ;;
    --dest)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for $1" >&2
        exit 2
      fi
      DEST="$2"
      shift 2
      ;;
    --include-optional)
      INCLUDE_OPTIONAL=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$LAYERS" ]]; then
  echo "Specify --layers <layer[,layer...]|all>." >&2
  usage >&2
  exit 2
fi

if [[ ! -f "$YAML_PATH" ]]; then
  echo "repos.yaml not found at $YAML_PATH" >&2
  exit 1
fi

if ! command -v awk >/dev/null 2>&1; then
  echo "awk was not found on PATH." >&2
  exit 1
fi

if [[ "$DRY_RUN" -ne 1 ]] && ! command -v git >/dev/null 2>&1; then
  echo "git was not found on PATH." >&2
  exit 1
fi

parse_repos() {
  awk '
    function clean(v) {
      sub(/^[[:space:]]+/, "", v)
      sub(/[[:space:]]+$/, "", v)
      gsub(/^"|"$/, "", v)
      return v
    }
    function flush() {
      if (id != "") {
        printf "%s\t%s\t%s\t%s\t%s\n", id, url, layer, kind, branch
      }
    }
    /^[[:space:]]*-[[:space:]]+id:/ {
      flush()
      line = $0
      sub(/^[[:space:]]*-[[:space:]]+id:/, "", line)
      id = clean(line)
      url = ""
      layer = ""
      kind = ""
      branch = ""
      next
    }
    /^[[:space:]][[:space:]]+url:/ {
      line = $0
      sub(/^[[:space:]]+url:/, "", line)
      url = clean(line)
      next
    }
    /^[[:space:]][[:space:]]+layer:/ {
      line = $0
      sub(/^[[:space:]]+layer:/, "", line)
      layer = clean(line)
      next
    }
    /^[[:space:]][[:space:]]+kind:/ {
      line = $0
      sub(/^[[:space:]]+kind:/, "", line)
      kind = clean(line)
      next
    }
    /^[[:space:]][[:space:]]+default_branch:/ {
      line = $0
      sub(/^[[:space:]]+default_branch:/, "", line)
      branch = clean(line)
      next
    }
    END { flush() }
  ' "$YAML_PATH"
}

REPOS_TSV="$(parse_repos)"
if [[ -z "$REPOS_TSV" ]]; then
  echo "No repositories found in repos.yaml." >&2
  exit 1
fi

KNOWN_LAYERS="$(printf '%s\n' "$REPOS_TSV" | cut -f3 | sort -u)"

SELECT_ALL=0
REQUESTED=()
IFS=',' read -r -a RAW_LAYERS <<< "$LAYERS"
for raw in "${RAW_LAYERS[@]}"; do
  value="$(printf '%s' "$raw" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  if [[ -z "$value" ]]; then
    continue
  fi
  if [[ "$value" == "all" || "$value" == "*" ]]; then
    SELECT_ALL=1
    continue
  fi
  if ! printf '%s\n' "$KNOWN_LAYERS" | grep -Fxq -- "$value"; then
    echo "Unknown layer '$value'. Valid layers:" >&2
    printf '  %s\n' $KNOWN_LAYERS >&2
    exit 2
  fi
  REQUESTED+=("$value")
done

if [[ "$SELECT_ALL" -ne 1 && "${#REQUESTED[@]}" -eq 0 ]]; then
  echo "No valid layers selected." >&2
  exit 2
fi

case "$DEST" in
  /*|[A-Za-z]:/*) ;;
  *) DEST="$REPO_ROOT/$DEST" ;;
esac

CLONED=0
SKIPPED=0

while IFS=$'\t' read -r id url layer kind branch; do
  if [[ -z "$id" ]]; then
    continue
  fi

  in_scope=0
  if [[ "$SELECT_ALL" -eq 1 ]]; then
    in_scope=1
  else
    for picked in "${REQUESTED[@]}"; do
      if [[ "$picked" == "$layer" ]]; then
        in_scope=1
        break
      fi
    done
  fi
  if [[ "$in_scope" -ne 1 ]]; then
    continue
  fi

  if [[ "$kind" == "optional-runtime" && "$INCLUDE_OPTIONAL" -ne 1 ]]; then
    echo "SKIP optional: $id ($layer) - pass --include-optional to clone"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  target="$DEST/$layer/$id"
  if [[ -e "$target" ]]; then
    echo "SKIP exists: $id at $target"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "DRY-RUN: git clone --depth 1 --branch $branch $url $target"
    continue
  fi

  mkdir -p "$DEST/$layer"
  echo "CLONE: $id -> $target (branch $branch)"
  git clone --depth 1 --branch "$branch" "$url" "$target"
  CLONED=$((CLONED + 1))
done <<< "$REPOS_TSV"

echo "Done. cloned=$CLONED skipped=$SKIPPED dry_run=$DRY_RUN"
