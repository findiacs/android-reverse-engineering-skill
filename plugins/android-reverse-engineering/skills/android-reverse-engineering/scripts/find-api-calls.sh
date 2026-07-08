#!/usr/bin/env bash
# find-api-calls.sh — Search decompiled source for API calls and HTTP endpoints
set -euo pipefail

usage() {
  cat <<EOF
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
EOF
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

# Two-pass execution cache
PATTERNS=()
SECTIONS=()
PATTERNS_I=()
SECTIONS_I=()

section() {
  echo
  echo "==== $1 ===="
  echo
}

# In pass 1, we just collect the patterns
run_grep() {
  local pattern="$1"
  local section_name="$2"
  PATTERNS+=("$pattern")
  SECTIONS+=("$section_name|$pattern")
}

run_grep_i() {
  local pattern="$1"
  local section_name="$2"
  PATTERNS_I+=("$pattern")
  SECTIONS_I+=("$section_name|$pattern")
}

# --- Collection Pass ---

# --- Retrofit ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  run_grep '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\(' "Retrofit Annotations"
  run_grep '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\(' "Retrofit Headers & Parameters"
  run_grep '(baseUrl|base_url)\s*\(' "Retrofit Base URL"
fi

# --- OkHttp ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  run_grep '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)' "OkHttp Request Building"
  run_grep '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()' "OkHttp URL Construction"
fi

# --- Volley ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  run_grep '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)' "Volley Requests"
fi

# --- Hardcoded URLs ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  run_grep '"https?://[^"]+' "Hardcoded URLs (http:// and https://)"
  run_grep '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)' "HttpURLConnection"
  run_grep '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)' "WebView URLs"
fi

# --- Auth patterns ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  run_grep_i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)' "Authentication & API Keys"
  run_grep_i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)' "Base URLs and Constants"
fi

# --- Execution Pass ---

# Collect all patterns into a single regex.
# We do case-insensitive search in the first pass for ALL patterns.
# This is safe because it only caches file names.
COMBINED_PATTERN=""
if [[ ${#PATTERNS[@]} -gt 0 ]]; then
  COMBINED_PATTERN=$(IFS="|"; echo "${PATTERNS[*]}")
fi
if [[ ${#PATTERNS_I[@]} -gt 0 ]]; then
  if [[ -n "$COMBINED_PATTERN" ]]; then
    COMBINED_PATTERN="$COMBINED_PATTERN|"
  fi
  COMBINED_PATTERN="${COMBINED_PATTERN}$(IFS="|"; echo "${PATTERNS_I[*]}")"
fi

if [[ -z "$COMBINED_PATTERN" ]]; then
  echo "No patterns selected."
  exit 0
fi

CACHE_FILE=$(mktemp)
trap 'rm -f "$CACHE_FILE"' EXIT

# Pass 1: find all files that contain ANY of our patterns
# We use -i for the combined search to catch the case-insensitive ones,
# it won't hurt the case-sensitive ones as we refine in Pass 2.
grep $GREP_OPTS -ilZE "$COMBINED_PATTERN" "$SOURCE_DIR" > "$CACHE_FILE" || true

if [[ ! -s "$CACHE_FILE" ]]; then
  # No files matched
  # We still want to output the section headers if the user expects them,
  # or we can just print the empty headers
  for sp in "${SECTIONS[@]}"; do
    section "${sp%%|*}"
  done
  for sp in "${SECTIONS_I[@]}"; do
    section "${sp%%|*}"
  done
  echo
  echo "=== Search complete ==="
  exit 0
fi

execute_section() {
  local section_pattern="$1"
  local case_insensitive="$2"

  local section_name="${section_pattern%%|*}"
  local pattern="${section_pattern#*|}"

  section "$section_name"

  local cmd="xargs -0 grep $GREP_OPTS -E"
  if [[ "$case_insensitive" == "true" ]]; then
    cmd="$cmd -i"
  fi

  # Append /dev/null to force grep to print the file name even if only 1 file matches
  eval "$cmd \"\$pattern\" /dev/null < \"\$CACHE_FILE\" 2>/dev/null || true"
}

# Pass 2: Execute each section only on the cached files
for sp in "${SECTIONS[@]}"; do
  execute_section "$sp" "false"
done

for sp in "${SECTIONS_I[@]}"; do
  execute_section "$sp" "true"
done

echo
echo "=== Search complete ==="
