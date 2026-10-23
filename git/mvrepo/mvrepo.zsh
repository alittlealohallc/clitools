#!/usr/bin/env zsh
set -euo pipefail

base_git="$HOME/git"
base_github="$HOME/git/github"
base_gitlab="$HOME/git/gitlab"

base_dirs=("$base_git" "$base_github" "$base_gitlab")
files=(package.json wrangler.toml wrangler.jsonc README.md)

old_arg=""
new_name=""
dest_arg=""  # optional: github|gitlab|same

usage() {
  cat <<'EOF'
Usage:
  mvrepo.zsh --new NEW_REPO_NAME [--old OLD_PATH] [--dest github|gitlab|same] [--user USERNAME]

ARGUMENTS:
  --new
  
Behavior:
  - Renames GitHub repo (remote + local folder + file updates) when origin host is github.com.
  - Renames GitLab repo name in origin URL when origin host is gitlab.com (remote rename via API is not performed).
  - Moves local folder to:
      github => ~/git/github/<repo>
      gitlab => ~/git/gitlab/<repo>
      same   => keep current base (where the repo root currently lives)
    Default is inferred from origin host.
  - Updates package.json, wrangler.toml, wrangler.jsonc, README.md by replacing old repo name with new.
  - Forces NEW_REPO_NAME (and thus the new local folder name) to lower-hyphen-case:
      - lowercase
      - underscores/spaces -> hyphens
      - collapses multiple hyphens
      - strips leading/trailing hyphens
      - keeps only a-z, 0-9, and hyphens (other chars removed)
EOF
}

# Convert arbitrary string to lower-hyphen-case suitable for repo/folder names.
to_lower_hyphen_case() {
  local s="${1:-}"

  # Lowercase (zsh)
  s="${s:l}"

  # Normalize separators to hyphens
  s="${s//_/-}"
  s="${s// /-}"
  s="${s//./-}"
  s="${s//\//-}"

  # Remove anything not alnum or hyphen
  s="$(print -r -- "$s" | perl -pe 's/[^a-z0-9-]+//g')"

  # Collapse repeated hyphens
  s="$(print -r -- "$s" | perl -pe 's/-{2,}/-/g')"

  # Trim leading/trailing hyphens
  s="$(print -r -- "$s" | perl -pe 's/^-+//; s/-+$//')"

  # Final sanity
  if [[ -z "$s" ]]; then
    echo "Resulting lower-hyphen-case name is empty. Input was invalid or contained no usable characters." >&2
    exit 2
  fi

  print -r -- "$s"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --new) new_name="${2:?missing value for --new}"; shift 2 ;;
    --old) old_arg="${2:?missing value for --old}"; shift 2 ;;
    --dest) dest_arg="${2:?missing value for --dest}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$new_name" ]] || { usage; exit 2; }

# Force lower-hyphen-case for repo + local folder names
new_name="$(to_lower_hyphen_case "$new_name")"

need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "Missing required command: $1" >&2; exit 2; }; }
need_cmd git
need_cmd gh
need_cmd perl

gh_auth_check() {
  local hostname="$1"
  gh auth status --hostname "$hostname" >/dev/null 2>&1 || {
    echo "gh is not authenticated for $hostname. Run: gh auth login --hostname $hostname" >&2
    exit 2
  }
}

parse_remote_url() {
  # Prints: provider owner repo
  local url="$1"
  local provider owner repo

  if [[ "$url" =~ ^git@github\.com:([^/]+)/([^/]+?)(\.git)?$ ]]; then
    provider="github"; owner="${match[1]}"; repo="${match[2]}"
    echo "$provider" "$owner" "$repo"; return 0
  fi
  if [[ "$url" =~ ^https?://github\.com/([^/]+)/([^/]+?)(\.git)?$ ]]; then
    provider="github"; owner="${match[1]}"; repo="${match[2]}"
    echo "$provider" "$owner" "$repo"; return 0
  fi

  if [[ "$url" =~ ^git@gitlab\.com:([^/]+)/([^/]+?)(\.git)?$ ]]; then
    provider="gitlab"; owner="${match[1]}"; repo="${match[2]}"
    echo "$provider" "$owner" "$repo"; return 0
  fi
  if [[ "$url" =~ ^https?://gitlab\.com/([^/]+)/([^/]+?)(\.git)?$ ]]; then
    provider="gitlab"; owner="${match[1]}"; repo="${match[2]}"
    echo "$provider" "$owner" "$repo"; return 0
  fi

  echo "Unsupported origin URL (expected GitHub or GitLab): $url" >&2
  return 1
}

repo_root_discovery() {
  if [[ -n "$old_arg" ]]; then
    [[ -d "$old_arg" ]] || { echo "--old path does not exist: $old_arg" >&2; exit 2; }
    cd "$old_arg"
  fi
  repo_root="$(git rev-parse --show-toplevel)"
  repo_root_abs="$(cd "$repo_root" && pwd -P)"
}

pick_best_base() {
  # Choose the longest matching base_dirs prefix.
  local best=""
  for b in "${base_dirs[@]}"; do
    local b_abs
    b_abs="$(cd "$b" 2>/dev/null && pwd -P || true)"
    [[ -z "$b_abs" ]] && continue
    if [[ "$repo_root_abs" == "$b_abs"/* ]] || [[ "$repo_root_abs" == "$b_abs" ]]; then
      if [[ -z "$best" || "${#b_abs}" -gt "${#best}" ]]; then
        best="$b_abs"
      fi
    fi
  done
  [[ -n "$best" ]] || {
    echo "repo root ($repo_root_abs) is not under: $base_git, $base_github, or $base_gitlab" >&2
    exit 2
  }
  echo "$best"
}

rel_path_under_base() {
  local base_abs="$1"
  # rel can be "." if repo_root_abs == base_abs
  echo "${repo_root_abs#"$base_abs"/}"
}

compute_new_root_abs() {
  local dest_base_abs="$1"
  local best_base_abs="$2"
  local rel
  rel="$(rel_path_under_base "$best_base_abs")"

  # If rel is '.' or empty, treat repo as directly under base.
  if [[ "$rel" == "." || -z "$rel" ]]; then
    echo "$dest_base_abs/$new_name"
    return 0
  fi

  local rel_dir
  rel_dir="$(dirname "$rel")"
  if [[ "$rel_dir" == "." ]]; then
    echo "$dest_base_abs/$new_name"
  else
    echo "$dest_base_abs/$rel_dir/$new_name"
  fi
}

replace_in_file() {
  local file="$1"
  [[ -f "$file" ]] || return 0

  # Replace old repo name and common URL/path variants.
  perl -0777 -pe "
    s/\Q${old_repo_name}\E/${new_name}/g;
    s/\Qgithub.com\/${owner}\/${old_repo_name}\E/github.com\/${owner}\/${new_name}/g;
    s/\Qgitlab.com\/${owner}\/${old_repo_name}\E/gitlab.com\/${owner}\/${new_name}/g;
    s#\Qhttps://github.com/${owner}/${old_repo_name}.git\E#https://github.com/${owner}/${new_name}.git#g;
    s#\Qhttps://gitlab.com/${owner}/${old_repo_name}.git\E#https://gitlab.com/${owner}/${new_name}.git#g;
    s/\Qgit@github.com:${owner}/${old_repo_name}.git\E/git@github.com:${owner}\/${new_name}.git/g;
    s/\Qgit@gitlab.com:${owner}/${old_repo_name}.git\E/git@gitlab.com:${owner}\/${new_name}.git/g;
  " -i "$file"
}

# --- Main ---
need_cmd gh
repo_root=""
repo_root_abs=""

repo_root_discovery

# Clean status precheck
if [[ -n "$(git status --porcelain)" ]]; then
  echo "Working tree is not clean. Commit/stash changes first." >&2
  git status -sb
  exit 2
fi

# Must be git repo with origin
git remote | grep -qx origin || { echo "No 'origin' remote found." >&2; exit 2; }
remote_url="$(git remote get-url origin)"
read -r provider owner old_repo_name < <(parse_remote_url "$remote_url")

# Best current base (for computing relative nesting)
best_base_abs="$(pick_best_base)"
dest_base_abs=""

# Destination selection
if [[ -z "$dest_arg" ]]; then
  if [[ "$provider" == "github" ]]; then dest_base_abs="$(cd "$base_github" && pwd -P)"; fi
  if [[ "$provider" == "gitlab" ]]; then dest_base_abs="$(cd "$base_gitlab" && pwd -P)"; fi
  [[ -z "$dest_base_abs" ]] && dest_base_abs="$best_base_abs"
else
  case "$dest_arg" in
    github) dest_base_abs="$(cd "$base_github" && pwd -P)" ;;
    gitlab) dest_base_abs="$(cd "$base_gitlab" && pwd -P)" ;;
    same) dest_base_abs="$best_base_abs" ;;
    *) echo "--dest must be github|gitlab|same" >&2; exit 2 ;;
  esac
fi

# Precheck: new folder doesn't exist under ~/git, ~/git/github, ~/git/gitlab
for b in "${base_dirs[@]}"; do
  b_abs="$(cd "$b" 2>/dev/null && pwd -P || true)"
  [[ -z "$b_abs" ]] && continue
  cand_abs="$(compute_new_root_abs "$b_abs" "$best_base_abs")"
  if [[ -e "$cand_abs" ]]; then
    echo "New target folder already exists locally: $cand_abs" >&2
    exit 2
  fi
done

# GitHub prechecks: ensure gh auth; ensure new repo doesn't already exist
if [[ "$provider" == "github" ]]; then
  gh_auth_check "github.com"
  if gh api "repos/${owner}/${new_name}" --method GET --silent >/dev/null 2>&1; then
    echo "GitHub repo already exists: ${owner}/${new_name}" >&2
    exit 2
  fi
fi

# Compute new root absolute and rename local folder
new_root_abs="$(compute_new_root_abs "$dest_base_abs" "$best_base_abs")"
new_root_dir="$(dirname "$new_root_abs")"
mkdir -p "$new_root_dir"

echo "Current repo: ${provider} ${owner}/${old_repo_name}"
echo "Renaming to: ${owner}/${new_name}"
echo "Remote: $remote_url"
echo "Renaming local folder: $repo_root_abs -> $new_root_abs"

cd "$(dirname "$repo_root_abs")"
mv "$repo_root" "$(basename "$new_root_abs")"
cd "$new_root_abs"

# Rename GitHub repository remotely (API) when provider is GitHub
if [[ "$provider" == "github" ]]; then
  echo "Renaming GitHub repo: ${owner}/${old_repo_name} -> ${owner}/${new_name}"
  gh api --method PATCH "repos/${owner}/${old_repo_name}" -f name="$new_name" >/dev/null
  gh repo view "${owner}/${new_name}" --json name >/dev/null
fi

# Update origin URL to match new repo name (works for both GitHub & GitLab URLs)
if [[ "$remote_url" =~ ^git@github\.com: ]]; then
  new_remote_url="git@github.com:${owner}/${new_name}.git"
elif [[ "$remote_url" =~ ^git@gitlab\.com: ]]; then
  new_remote_url="git@gitlab.com:${owner}/${new_name}.git"
elif [[ "$remote_url" =~ ^https?://github\.com/ ]]; then
  new_remote_url="https://github.com/${owner}/${new_name}.git"
elif [[ "$remote_url" =~ ^https?://gitlab\.com/ ]]; then
  new_remote_url="https://gitlab.com/${owner}/${new_name}.git"
else
  echo "Warning: could not infer remote url rewrite; leaving origin unchanged." >&2
  new_remote_url=""
fi

if [[ -n "${new_remote_url:-}" ]]; then
  git remote set-url origin "$new_remote_url"
fi

echo "Updating files: ${files[*]}"
for f in "${files[@]}"; do
  replace_in_file "$f"
done

echo "Verification:"
echo "- pwd: $(pwd -P)"
echo "- origin: $(git remote get-url origin)"
echo "- git status: "
git status -sb

# Best-effort check old repo name removed
missing_count=0
for f in "${files[@]}"; do
  [[ -f "$f" ]] || continue
  if grep -q "$old_repo_name" "$f"; then
    echo "  - Still found old repo name in: $f"
    ((missing_count++)) || true
  fi
done

if [[ "$missing_count" -eq 0 ]]; then
  echo " - Old repo name not found in selected files."
else
  echo " - Old repo name still appears in $missing_count file(s) above."
fi

echo "Diff stat:"
git diff --stat || true
echo "Done."
