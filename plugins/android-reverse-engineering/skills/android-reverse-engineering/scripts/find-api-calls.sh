#!/usr/bin/env bash
# find-api-calls.sh — Search decompiled source for API calls and HTTP endpoints
set -euo pipefail

usage() {
  cat <<'EOF'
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

# ⚡ Bolt Optimization: Use a two-pass grep architecture to reduce I/O.
# Instead of searching the entire directory for every pattern, we combine patterns,
# do one recursive pass to find matching files, and then search only those files.

CACHE_FILE=$(mktemp)
trap 'rm -f "$CACHE_FILE"' EXIT
declare -a COLLECTED_PATTERNS=()
PASS="collect"

section() {
  if [[ "$PASS" == "execute" ]]; then
    echo
    echo "==== $1 ===="
    echo
  fi
}

run_grep() {
  local pattern=""
  local case_insensitive=false

  if [[ "${1:-}" == "-i" ]]; then
    case_insensitive=true
    pattern="$2"
  else
    pattern="$1"
  fi

  if [[ "$PASS" == "collect" ]]; then
    COLLECTED_PATTERNS+=("$pattern")
  else
    # PASS == "execute"
    if [[ -s "$CACHE_FILE" ]]; then
      if [[ "$case_insensitive" == true ]]; then
        # shellcheck disable=SC2086
        xargs -0 grep $GREP_OPTS -iE "$pattern" /dev/null < "$CACHE_FILE" 2>/dev/null || true
      else
        # shellcheck disable=SC2086
        xargs -0 grep $GREP_OPTS -E "$pattern" /dev/null < "$CACHE_FILE" 2>/dev/null || true
      fi
    fi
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

# 1. Collection Pass
PASS="collect"
execute_searches

# Build combined regex
COMBINED_PATTERN=$(IFS='|'; echo "${COLLECTED_PATTERNS[*]}")

# Cache matching files (case-insensitive to catch both normal and -i patterns)
if [[ -n "$COMBINED_PATTERN" ]]; then
  # shellcheck disable=SC2086
  grep -rilZE $GREP_OPTS "$COMBINED_PATTERN" "$SOURCE_DIR" > "$CACHE_FILE" 2>/dev/null || true
fi

# 2. Execution Pass
PASS="execute"
execute_searches

echo
echo "=== Search complete ==="