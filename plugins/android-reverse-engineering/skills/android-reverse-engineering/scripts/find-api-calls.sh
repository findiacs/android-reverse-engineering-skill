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

section() {
  echo
  echo "==== $1 ===="
  echo
}

PATTERNS=()

run_grep_collect() {
  local pattern="$1"
  if [[ "$1" == "-i" ]]; then
    pattern="$2"
  fi
  PATTERNS+=("$pattern")
}

run_sections() {
  local runner="$1"

  # --- Retrofit ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
    [[ "$runner" == "run_grep_exec" ]] && section "Retrofit Annotations"
    $runner '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
    [[ "$runner" == "run_grep_exec" ]] && section "Retrofit Headers & Parameters"
    $runner '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
    [[ "$runner" == "run_grep_exec" ]] && section "Retrofit Base URL"
    $runner '(baseUrl|base_url)\s*\('
  fi

  # --- OkHttp ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
    [[ "$runner" == "run_grep_exec" ]] && section "OkHttp Request Building"
    $runner '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
    [[ "$runner" == "run_grep_exec" ]] && section "OkHttp URL Construction"
    $runner '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
  fi

  # --- Volley ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
    [[ "$runner" == "run_grep_exec" ]] && section "Volley Requests"
    $runner '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
  fi

  # --- Hardcoded URLs ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
    [[ "$runner" == "run_grep_exec" ]] && section "Hardcoded URLs (http:// and https://)"
    $runner '"https?://[^"]+'
    [[ "$runner" == "run_grep_exec" ]] && section "HttpURLConnection"
    $runner '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
    [[ "$runner" == "run_grep_exec" ]] && section "WebView URLs"
    $runner '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
  fi

  # --- Auth patterns ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
    [[ "$runner" == "run_grep_exec" ]] && section "Authentication & API Keys"
    $runner -i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
    [[ "$runner" == "run_grep_exec" ]] && section "Base URLs and Constants"
    $runner -i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
  fi
}

run_sections "run_grep_collect"

# Build combined pattern for the first pass cache
COMBINED_PATTERN=$(IFS="|"; echo "${PATTERNS[*]}")

# Setup temp file for pass 1 cache
TMP_FILE=$(mktemp -t find-api-calls-XXXXXX)
trap 'rm -f "$TMP_FILE"' EXIT

# Pass 1: Cache files matching any pattern
# We use -rilZE to recursively list files with matches, ignoring case, using extended regex, and outputting null-terminated names.
# shellcheck disable=SC2086
grep -rilZE $GREP_OPTS -E "$COMBINED_PATTERN" "$SOURCE_DIR" > "$TMP_FILE" || true

run_grep_exec() {
  local grep_flags=""
  if [[ "$1" == "-i" ]]; then
    grep_flags="-i"
    shift
  fi
  local pattern="$1"

  if [ -s "$TMP_FILE" ]; then
    # We pass /dev/null as an explicit argument so that grep always outputs the filename
    # even if xargs only passes a single file.
    # shellcheck disable=SC2086
    xargs -0 -r grep $grep_flags $GREP_OPTS -E "$pattern" /dev/null < "$TMP_FILE" 2>/dev/null || true
  fi
}

run_sections "run_grep_exec"

echo
echo "=== Search complete ==="
