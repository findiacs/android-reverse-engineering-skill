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

GREP_INCLUDES="--include=*.java --include=*.kt"

section() {
  echo
  echo "==== $1 ===="
  echo
}

run_grep() {
  local ignore_case=""
  local pattern=""
  if [[ "$1" == "-i" ]]; then
    ignore_case="-i"
    pattern="$2"
  else
    pattern="$1"
  fi

  if [[ "$PASS" == 1 ]]; then
    PATTERNS+=("$pattern")
  elif [[ "$PASS" == 2 ]]; then
    if [[ -n "${SECTION_NAME:-}" ]]; then
      section "$SECTION_NAME"
      SECTION_NAME=""
    fi
    # shellcheck disable=SC2086
    xargs -0 grep -Hn $GREP_INCLUDES $ignore_case -E "$pattern" /dev/null < "$CACHE_FILE" 2>/dev/null || true
  fi
}

do_searches() {
  # --- Retrofit ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
    SECTION_NAME="Retrofit Annotations"
    run_grep '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
    SECTION_NAME="Retrofit Headers & Parameters"
    run_grep '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
    SECTION_NAME="Retrofit Base URL"
    run_grep '(baseUrl|base_url)\s*\('
  fi

  # --- OkHttp ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
    SECTION_NAME="OkHttp Request Building"
    run_grep '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
    SECTION_NAME="OkHttp URL Construction"
    run_grep '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
  fi

  # --- Volley ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
    SECTION_NAME="Volley Requests"
    run_grep '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
  fi

  # --- Hardcoded URLs ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
    SECTION_NAME="Hardcoded URLs (http:// and https://)"
    run_grep '"https?://[^"]+'
    SECTION_NAME="HttpURLConnection"
    run_grep '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
    SECTION_NAME="WebView URLs"
    run_grep '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
  fi

  # --- Auth patterns ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
    SECTION_NAME="Authentication & API Keys"
    run_grep -i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
    SECTION_NAME="Base URLs and Constants"
    run_grep -i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
  fi
}

CACHE_FILE=$(mktemp)
trap 'rm -f "$CACHE_FILE"' EXIT

PATTERNS=()
PASS=1
do_searches

if [[ ${#PATTERNS[@]} -gt 0 ]]; then
  COMBINED_REGEX=$(IFS="|"; echo "${PATTERNS[*]}")

  # shellcheck disable=SC2086
  grep -rilZE $GREP_INCLUDES "$COMBINED_REGEX" "$SOURCE_DIR" > "$CACHE_FILE" 2>/dev/null || true

  PASS=2
  do_searches
fi

echo
echo "=== Search complete ==="
