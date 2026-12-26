#!/bin/zsh
# md-default-app.zsh
# Inspects the default app for a file's extension, reports options, and
# optionally reassigns it.
# Usage: md-default-app.zsh "<file>" ["<suggested app name>"]

set -u

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 \"<file>\" [\"<suggested app name>\"]"
  exit 1
fi

FILE="$1"
SUGGESTED_NAME="${2:-TextEdit}"

# --- Preflight checks -------------------------------------------------------
if [[ ! -e "$FILE" ]]; then
  echo "Error: '$FILE' not found."
  exit 1
fi

EXT="${FILE:e}"
if [[ -z "$EXT" ]]; then
  echo "Error: '$FILE' has no extension."
  exit 1
fi

if ! command -v duti >/dev/null 2>&1; then
  echo "Error: duti is not installed. Run: brew install duti"
  exit 1
fi

# --- 1. Check current default app ------------------------------------------
# duti -x returns three lines: app name, app path, bundle ID
DEFAULT_INFO=("${(@f)$(duti -x "$EXT" 2>/dev/null)}")
DEFAULT_NAME="${DEFAULT_INFO[1]:-none}"
DEFAULT_PATH="${DEFAULT_INFO[2]:-none}"
DEFAULT_ID="${DEFAULT_INFO[3]:-none}"

CONTENT_TYPE=$(mdls -raw -name kMDItemContentType "$FILE" 2>/dev/null)
FILE_TYPE=$(file -b "$FILE")

WARNING=""
if [[ "$FILE_TYPE" == *executable* || "$FILE_TYPE" == *Mach-O* || "$FILE_TYPE" == *bundle* ]]; then
  WARNING="File reports as '$FILE_TYPE'. Verify its origin before opening it."
fi

# --- 2. Resolve the suggested app -------------------------------------------
SUGGESTED_ID=$(osascript -e "id of app \"$SUGGESTED_NAME\"" 2>/dev/null)

# --- 3. Find other apps that claim this extension ---------------------------
# Heuristic: scans each app's Info.plist for the extension or Markdown UTI.
typeset -a CAND_NAMES CAND_IDS
for app in /Applications/*.app(N) /System/Applications/*.app(N) ~/Applications/*.app(N); do
  plist="$app/Contents/Info.plist"
  [[ -f "$plist" ]] || continue
  if plutil -convert xml1 -o - "$plist" 2>/dev/null | \
     grep -qE "<string>(${EXT}|markdown|net\.daringfireball\.markdown|public\.markdown)</string>"; then
    bid=$(mdls -raw -name kMDItemCFBundleIdentifier "$app" 2>/dev/null)
    [[ -n "$bid" && "$bid" != "(null)" ]] || continue
    CAND_NAMES+=("$(basename "$app" .app)")
    CAND_IDS+=("$bid")
  fi
done

# --- 4. Report findings -----------------------------------------------------
echo ""
echo "=== Findings ==="
echo "File:               $FILE"
echo "Extension:          .$EXT"
echo "Content type:       ${CONTENT_TYPE:-unknown}"
echo "File type:          $FILE_TYPE"
echo "Current default:    $DEFAULT_NAME ($DEFAULT_ID)"
echo "Suggested app:      $SUGGESTED_NAME (${SUGGESTED_ID:-not found})"
echo "Other capable apps:"
if (( ${#CAND_NAMES} == 0 )); then
  echo "  None detected"
else
  for i in {1..${#CAND_NAMES}}; do
    echo "  - ${CAND_NAMES[$i]} (${CAND_IDS[$i]})"
  done
fi
[[ -n "$WARNING" ]] && echo "WARNING: $WARNING"
echo ""

# --- Build the option list ---------------------------------------------------
typeset -a OPT_NAMES OPT_IDS
OPT_NAMES+=("Do nothing (keep $DEFAULT_NAME)")
OPT_IDS+=("")

if [[ -n "$SUGGESTED_ID" ]]; then
  OPT_NAMES+=("Use suggested app: $SUGGESTED_NAME")
  OPT_IDS+=("$SUGGESTED_ID")
fi

for i in {1..${#CAND_NAMES}}; do
  if [[ "${CAND_IDS[$i]}" != "$SUGGESTED_ID" ]]; then
    OPT_NAMES+=("Use ${CAND_NAMES[$i]}")
    OPT_IDS+=("${CAND_IDS[$i]}")
  fi
done

# --- 5. Prompt for action ---------------------------------------------------
echo "Options:"
for i in {1..${#OPT_NAMES}}; do
  echo "  $i) ${OPT_NAMES[$i]}"
done
echo ""

read "choice?Select an option [1]: "
choice="${choice:-1}"

if [[ ! "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#OPT_NAMES} )); then
  echo "Invalid selection. No changes made."
  exit 1
fi

if (( choice == 1 )); then
  echo "No changes made."
  exit 0
fi

# --- 6. Perform action and report -------------------------------------------
TARGET_ID="${OPT_IDS[$choice]}"
TARGET_NAME="${OPT_NAMES[$choice]}"

echo "Setting default for .$EXT to $TARGET_ID..."
if duti -s "$TARGET_ID" "$EXT" all; then
  NEW_ID=$(duti -x "$EXT" 2>/dev/null | sed -n 3p)
  echo "Success. Default for .$EXT is now: $NEW_ID"
  echo ""
  echo "Further actions, if the warning returns:"
  echo "  - Check the file: file \"$FILE\""
  echo "  - Remove quarantine only if you trust the source:"
  echo "    xattr -d com.apple.quarantine \"$FILE\""
  echo "  - Rebuild the Launch Services database and restart:"
  echo "    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user"
else
  echo "Error: duti could not set the default. Check that '$TARGET_ID' is installed."
  exit 1
fi
