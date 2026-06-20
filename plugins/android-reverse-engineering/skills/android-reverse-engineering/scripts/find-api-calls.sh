#!/usr/bin/env bash
# find-api-calls.sh — Search decompiled source for API calls and HTTP endpoints
# ⚡ Bolt: Optimized I/O using a two-pass cache pattern to reduce redundant disk reads.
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

# ⚡ Bolt: Two-pass execution context variables
COLLECTION_MODE=true
PATTERNS=()
MATCHING_FILES_LIST=""

section() {
  if [[ "$COLLECTION_MODE" == false ]]; then
    echo
    echo "==== $1 ===="
    echo
  fi
}

run_grep() {
  local grep_flags=""
  local pattern=""

  # Parse optional arguments to avoid mistaking flags like -i for the pattern
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -i) grep_flags="-i"; shift ;;
      *) pattern="$1"; shift ;;
    esac
  done

  if [[ "$COLLECTION_MODE" == true ]]; then
    # Add to pattern list for the initial bulk scan
    PATTERNS+=("$pattern")
  else
    # In execution mode, skip if there are no matching files at all
    if [[ ! -s "$MATCHING_FILES_LIST" ]]; then
      return 0
    fi

    # ⚡ Bolt: Using xargs and /dev/null ensures fast execution over the cached list of files
    # while preserving standard grep formatting (prepend filename:line:)
    # shellcheck disable=SC2086
    tr '\n' '\0' < "$MATCHING_FILES_LIST" | xargs -0 grep $GREP_OPTS $grep_flags -E "$pattern" /dev/null 2>/dev/null || true
  fi
}

execute_searches() {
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
    run_grep -i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
    section "Base URLs and Constants"
    run_grep -i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
  fi
}

# ⚡ Bolt: Pass 1 - Collection Mode
COLLECTION_MODE=true
execute_searches

if [[ ${#PATTERNS[@]} -gt 0 ]]; then
  COMBINED_REGEX=$(IFS="|"; echo "${PATTERNS[*]}")

  MATCHING_FILES_LIST=$(mktemp -t api-calls-XXXXXX)
  trap 'rm -f "$MATCHING_FILES_LIST"' EXIT

  # Run a single optimized grep pass to cache matching file paths
  grep $GREP_OPTS -ilE "$COMBINED_REGEX" "$SOURCE_DIR" 2>/dev/null > "$MATCHING_FILES_LIST" || true

  # ⚡ Bolt: Pass 2 - Execution Mode using cached files
  COLLECTION_MODE=false
  execute_searches
else
  # Fallback if no patterns are selected
  COLLECTION_MODE=false
  execute_searches
fi

echo
echo "=== Search complete ==="