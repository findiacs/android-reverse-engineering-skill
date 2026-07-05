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

# Array to collect patterns for the first pass cache
CACHE_PATTERNS=()

add_pattern() {
  # We just collect patterns, but since we will use grep -iE, we don't need to worry about case sensitivity here
  CACHE_PATTERNS+=("$1")
}

section() {
  echo
  echo "==== $1 ===="
  echo
}

MATCHING_FILES_LIST=""

run_grep() {
  local pattern="$1"
  local grep_flags=""
  if [[ "$#" -gt 1 && "$2" == "-i" ]]; then
    grep_flags="-i"
  fi

  if [[ -s "$MATCHING_FILES_LIST" ]]; then
    if [[ -n "$grep_flags" ]]; then
      xargs -0 grep -rn --include="*.java" --include="*.kt" -E $grep_flags "$pattern" /dev/null < "$MATCHING_FILES_LIST" 2>/dev/null || true
    else
      xargs -0 grep -rn --include="*.java" --include="*.kt" -E "$pattern" /dev/null < "$MATCHING_FILES_LIST" 2>/dev/null || true
    fi
  fi
}

# --- Collection Pass ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  add_pattern '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  add_pattern '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  add_pattern '(baseUrl|base_url)\s*\('
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  add_pattern '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  add_pattern '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  add_pattern '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  add_pattern '"https?://[^"]+'
  add_pattern '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  add_pattern '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  add_pattern '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
  add_pattern '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
fi

# Build combined pattern
COMBINED_PATTERN=""
for p in "${CACHE_PATTERNS[@]}"; do
  if [[ -z "$COMBINED_PATTERN" ]]; then
    COMBINED_PATTERN="$p"
  else
    COMBINED_PATTERN="$COMBINED_PATTERN|$p"
  fi
done

MATCHING_FILES_LIST=$(mktemp)
trap 'rm -f "$MATCHING_FILES_LIST"' EXIT

if [[ -n "$COMBINED_PATTERN" ]]; then
  # Find all matching files and store them null-separated
  # Use -i to catch both case-sensitive and case-insensitive matches from the second pass
  grep -rilZE --include="*.java" --include="*.kt" "$COMBINED_PATTERN" "$SOURCE_DIR" > "$MATCHING_FILES_LIST" 2>/dev/null || true
fi

# --- Execution Pass ---

# --- Retrofit ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  section "Retrofit Annotations"
  run_grep '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  section "Retrofit Headers & Parameters"
  run_grep '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  section "Retrofit Base URL"
  run_grep '(baseUrl|base_url)\s*\('
fi

# --- OkHttp ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  section "OkHttp Request Building"
  run_grep '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  section "OkHttp URL Construction"
  run_grep '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

# --- Volley ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  section "Volley Requests"
  run_grep '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

# --- Hardcoded URLs ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  section "Hardcoded URLs (http:// and https://)"
  run_grep '"https?://[^"]+'
  section "HttpURLConnection"
  run_grep '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  section "WebView URLs"
  run_grep '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

# --- Auth patterns ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  section "Authentication & API Keys"
  run_grep '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)' -i
  section "Base URLs and Constants"
  run_grep '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)' -i
fi

echo
