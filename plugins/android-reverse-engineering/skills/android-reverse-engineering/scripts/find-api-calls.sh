#!/usr/bin/env bash
# find-api-calls.sh — Search decompiled source for API calls and HTTP endpoints
set -euo pipefail

usage() {
  cat <<HELP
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
HELP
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
CACHE_FILE=$(mktemp -t find_api_calls_cache_XXXXXX)
trap 'rm -f "$CACHE_FILE"' EXIT

section() {
  echo
  echo "==== $1 ===="
  echo
}

# --- Collection phase ---
PATTERNS=()
I_PATTERNS=() # Case-insensitive patterns

collect_pattern() {
  local pattern="$1"
  local is_insensitive="${2:-false}"
  if [[ "$is_insensitive" == true ]]; then
    I_PATTERNS+=("$pattern")
  else
    PATTERNS+=("$pattern")
  fi
}

run_grep() {
  local pattern="$1"
  local is_insensitive="${2:-false}"
  local opts="-E"
  if [[ "$is_insensitive" == true ]]; then
    opts="-iE"
  fi

  if [[ -s "$CACHE_FILE" ]]; then
    # shellcheck disable=SC2086
    xargs -0 grep $GREP_OPTS $opts "$pattern" /dev/null < "$CACHE_FILE" 2>/dev/null || true
  fi
}

if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  collect_pattern '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  collect_pattern '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  collect_pattern '(baseUrl|base_url)\s*\('
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  collect_pattern '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  collect_pattern '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  collect_pattern '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  collect_pattern '"https?://[^"]+'
  collect_pattern '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  collect_pattern '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  collect_pattern '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)' true
  collect_pattern '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)' true
fi

# Build combined regexes
COMBINED_REGEX=""
if [[ ${#PATTERNS[@]} -gt 0 ]]; then
  COMBINED_REGEX=$(IFS="|"; echo "${PATTERNS[*]}")
fi

COMBINED_I_REGEX=""
if [[ ${#I_PATTERNS[@]} -gt 0 ]]; then
  COMBINED_I_REGEX=$(IFS="|"; echo "${I_PATTERNS[*]}")
fi

# Execute first pass to find matching files
# Combine all patterns into a single case-insensitive search for maximum performance
ALL_PATTERNS=""
if [[ -n "$COMBINED_REGEX" && -n "$COMBINED_I_REGEX" ]]; then
  ALL_PATTERNS="${COMBINED_REGEX}|${COMBINED_I_REGEX}"
elif [[ -n "$COMBINED_REGEX" ]]; then
  ALL_PATTERNS="$COMBINED_REGEX"
elif [[ -n "$COMBINED_I_REGEX" ]]; then
  ALL_PATTERNS="$COMBINED_I_REGEX"
fi

if [[ -n "$ALL_PATTERNS" ]]; then
  # shellcheck disable=SC2086
  grep -rilZE $GREP_OPTS "$ALL_PATTERNS" "$SOURCE_DIR" 2>/dev/null > "$CACHE_FILE" || true
fi

# --- Execution phase ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  section "Retrofit Annotations"
  run_grep '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  section "Retrofit Headers & Parameters"
  run_grep '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  section "Retrofit Base URL"
  run_grep '(baseUrl|base_url)\s*\('
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  section "OkHttp Request Building"
  run_grep '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  section "OkHttp URL Construction"
  run_grep '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  section "Volley Requests"
  run_grep '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  section "Hardcoded URLs (http:// and https://)"
  run_grep '"https?://[^"]+'
  section "HttpURLConnection"
  run_grep '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  section "WebView URLs"
  run_grep '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  section "Authentication & API Keys"
  run_grep '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)' true
  section "Base URLs and Constants"
  run_grep '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)' true
fi

echo
echo "=== Search complete ==="
