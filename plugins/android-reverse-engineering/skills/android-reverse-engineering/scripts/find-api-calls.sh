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

# We use two-pass architecture to massively reduce disk I/O when scanning large directories
# Pass 1: Build a combined regex and find all files matching AT LEAST ONE pattern
# Pass 2: Run specific individual grep searches against ONLY the pre-filtered files using xargs
GREP_OPTS="--include=*.java --include=*.kt"
TMP_FILE_LIST=$(mktemp -t find-api-calls-XXXXXX.tmp)
trap 'rm -f "$TMP_FILE_LIST"' EXIT

section() {
  echo
  echo "==== $1 ===="
  echo
}

# Phase 1: Build the unified regex
COMBINED_REGEX=""
add_to_regex() {
  local pattern="$1"
  if [[ -z "$COMBINED_REGEX" ]]; then
    COMBINED_REGEX="$pattern"
  else
    COMBINED_REGEX="$COMBINED_REGEX|$pattern"
  fi
}

PATTERNS=()

add_pattern() {
  local section_name="$1"
  local opts=""
  if [[ "$2" == "-i" ]]; then
    opts="-i"
    shift
  fi
  local pattern="$2"
  PATTERNS+=("$section_name|$opts|$pattern")

  # For the combined regex, we just add the pattern.
  # Note: The combined regex is case-insensitive if ANY pattern is case-insensitive,
  # which is fine as it's just a pre-filter.
  add_to_regex "$pattern"
}

# --- Retrofit ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  add_pattern "Retrofit Annotations" '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  add_pattern "Retrofit Headers & Parameters" '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  add_pattern "Retrofit Base URL" '(baseUrl|base_url)\s*\('
fi

# --- OkHttp ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  add_pattern "OkHttp Request Building" '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  add_pattern "OkHttp URL Construction" '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

# --- Volley ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  add_pattern "Volley Requests" '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

# --- Hardcoded URLs ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  add_pattern "Hardcoded URLs (http:// and https://)" '"https?://[^"]+'
  add_pattern "HttpURLConnection" '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  add_pattern "WebView URLs" '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

# --- Auth patterns ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  add_pattern "Authentication & API Keys" -i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
  add_pattern "Base URLs and Constants" -i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
fi

# Phase 2: Pre-filter files
# Run a single grep to find all files containing at least one match.
# shellcheck disable=SC2086
grep -rilZE $GREP_OPTS "$COMBINED_REGEX" "$SOURCE_DIR" > "$TMP_FILE_LIST" 2>/dev/null || true

run_grep() {
  local opts="$1"
  local pattern="$2"
  # Only run if there are matching files
  if [[ -s "$TMP_FILE_LIST" ]]; then
    # shellcheck disable=SC2086
    xargs -0 grep -E -n $opts "$pattern" /dev/null < "$TMP_FILE_LIST" 2>/dev/null || true
  fi
}

# Phase 3: Exact matches against filtered files
for item in "${PATTERNS[@]}"; do
  IFS="|" read -r section_name opts pattern <<< "$item"
  section "$section_name"
  run_grep "$opts" "$pattern"
done

echo
echo "=== Search complete ==="
