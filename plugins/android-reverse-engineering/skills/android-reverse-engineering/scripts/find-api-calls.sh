#!/usr/bin/env bash
# find-api-calls.sh — Search decompiled source for API calls and HTTP endpoints
set -euo pipefail

usage() {
  cat <<HELP_EOF
Usage: find-api-calls.sh <source-dir> [OPTIONS]

Search decompiled Java/Kotlin source for HTTP API calls and endpoints.

Arguments:
  <source-dir>    Path to the decompiled sources directory

Options:
  --retrofit      Search only for Retrofit annotations
  --okhttp        Search only for OkHttp patterns
  --volley        Search only for Volley patterns
  --urls          Search only for hardcoded URLs
  --auth          Search only for auth-related patterns
  --all           Search all patterns (default)
  -h, --help      Show this help message

Output:
  Results are printed as file:line:match for easy navigation.
HELP_EOF
  exit 0
}

SOURCE_DIR=""
SEARCH_RETROFIT=false
SEARCH_OKHTTP=false
SEARCH_VOLLEY=false
SEARCH_URLS=false
SEARCH_AUTH=false
SEARCH_ALL=true

while [[ $# -gt 0 ]]; do
  case "$1" in
    --retrofit) SEARCH_RETROFIT=true; SEARCH_ALL=false; shift ;;
    --okhttp)   SEARCH_OKHTTP=true;   SEARCH_ALL=false; shift ;;
    --volley)   SEARCH_VOLLEY=true;    SEARCH_ALL=false; shift ;;
    --urls)     SEARCH_URLS=true;      SEARCH_ALL=false; shift ;;
    --auth)     SEARCH_AUTH=true;      SEARCH_ALL=false; shift ;;
    --all)      SEARCH_ALL=true; shift ;;
    -h|--help)  usage ;;
    -*)         echo "Error: Unknown option $1" >&2; usage ;;
    *)          SOURCE_DIR="$1"; shift ;;
  esac
done

if [[ -z "$SOURCE_DIR" ]]; then
  echo "Error: No source directory specified." >&2
  usage
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Error: Directory not found: $SOURCE_DIR" >&2
  exit 1
fi

GREP_OPTS="-rn --include=*.java --include=*.kt"

section() {
  echo
  echo "==== $1 ===="
  echo
}

# ⚡ Bolt: Two-pass execution model for performance optimization.
# 1. Collection Pass: Build an array of search tasks (Title + Pattern)
#    and a combined regex pattern for all searches.
# 2. Filtering Pass: Use `grep -lE` with the combined regex to find
#    all matching files ONCE and cache them.
# 3. Execution Pass: Use `xargs` to run individual grep commands
#    ONLY on the subset of files that matched the combined regex,
#    saving significant I/O on large directories.

TASKS=()
COMBINED_PATTERN=""

add_task() {
  local title="$1"
  local pattern="$2"
  local is_case_insensitive="${3:-false}"

  # Store task data
  TASKS+=("$title" "$pattern" "$is_case_insensitive")

  # Add to combined pattern.
  if [[ -z "$COMBINED_PATTERN" ]]; then
    COMBINED_PATTERN="($pattern)"
  else
    COMBINED_PATTERN="$COMBINED_PATTERN|($pattern)"
  fi
}

# --- Retrofit ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  add_task "Retrofit Annotations" '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  add_task "Retrofit Headers & Parameters" '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  add_task "Retrofit Base URL" '(baseUrl|base_url)\s*\('
fi

# --- OkHttp ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  add_task "OkHttp Request Building" '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  add_task "OkHttp URL Construction" '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

# --- Volley ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  add_task "Volley Requests" '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

# --- Hardcoded URLs ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  add_task "Hardcoded URLs (http:// and https://)" '"https?://[^"]+'
  add_task "HttpURLConnection" '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  add_task "WebView URLs" '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

# --- Auth patterns ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  add_task "Authentication & API Keys" '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)' true
  add_task "Base URLs and Constants" '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)' true
fi

if [[ ${#TASKS[@]} -eq 0 ]]; then
  echo "=== Search complete ==="
  exit 0
fi

# Create secure temporary file for the file list cache
CACHE_FILE=$(mktemp -t find-api-calls-XXXXXX.tmp)
trap 'rm -f "$CACHE_FILE"' EXIT

# Ensure GREP_OPTS doesn't contain --color arguments that would corrupt filenames
CLEAN_OPTS=$(echo "$GREP_OPTS" | sed -E 's/--color(=[a-zA-Z]+)?//g')

# First pass: Find all files that match ANY pattern, case-insensitively to cover all bases
# shellcheck disable=SC2086
grep -lE -i $CLEAN_OPTS "$COMBINED_PATTERN" "$SOURCE_DIR" 2>/dev/null > "$CACHE_FILE" || true

# Check if cache is empty
if [[ ! -s "$CACHE_FILE" ]]; then
  # Print empty sections to match original script behavior
  for (( i=0; i<${#TASKS[@]}; i+=3 )); do
    title="${TASKS[i]}"
    section "$title"
  done
  echo
  echo "=== Search complete ==="
  exit 0
fi

# Second pass: Execute individual searches ONLY on the matching files
for (( i=0; i<${#TASKS[@]}; i+=3 )); do
  title="${TASKS[i]}"
  pattern="${TASKS[i+1]}"
  is_case_insensitive="${TASKS[i+2]}"

  section "$title"

  # We use the native grep line numbers and filenames by passing /dev/null as an extra file
  # to guarantee that grep always prefixes lines with the filename, even if xargs only passes 1 file.
  if [[ "$is_case_insensitive" == true ]]; then
    # shellcheck disable=SC2086
    tr '\n' '\0' < "$CACHE_FILE" | xargs -0 grep -E -i $GREP_OPTS "$pattern" /dev/null 2>/dev/null || true
  else
    # shellcheck disable=SC2086
    tr '\n' '\0' < "$CACHE_FILE" | xargs -0 grep -E $GREP_OPTS "$pattern" /dev/null 2>/dev/null || true
  fi
done

echo
echo "=== Search complete ==="
