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

# Optimization: We use a two-pass approach.
# Pass 1: Collect all regex patterns that we want to search for.
# Pass 2: Combine them into one big regex, run ONE grep across the entire source directory,
#         and save the output to a temporary cache file.
# Pass 3: Re-run the individual searches against the much smaller cache file.

CACHE_FILE=""
PASS=1
ALL_PATTERNS=()

section() {
  if [[ "$PASS" -eq 2 ]]; then
    echo
    echo "==== $1 ===="
    echo
  fi
}

run_grep() {
  local opts=""
  local pattern=""

  if [[ "$1" == "-i" ]]; then
    opts="-i"
    pattern="$2"
  else
    pattern="$1"
  fi

  if [[ "$PASS" -eq 1 ]]; then
    ALL_PATTERNS+=("$pattern")
  else
    # In pass 2, we search the cache file. The cache file has lines formatted as:
    # file_path:line_number:content
    # We constrain our regex to only match the content part to avoid false positives
    # on file paths (e.g. matching 'WebViewClient' in 'WebViewClient.java:1:...')
    local cache_pattern=":[0-9]+:.*(${pattern})"
    if [[ -n "$opts" ]]; then
      # We use grep instead of grep $GREP_OPTS because we are searching a single file now.
      grep -E $opts "$cache_pattern" "$CACHE_FILE" 2>/dev/null || true
    else
      grep -E "$cache_pattern" "$CACHE_FILE" 2>/dev/null || true
    fi
  fi
}

run_all_sections() {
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

execute_searches() {
  # Pass 1: Collect patterns
  PASS=1
  run_all_sections

  if [[ ${#ALL_PATTERNS[@]} -eq 0 ]]; then
    echo
    echo "=== Search complete ==="
    return
  fi

  # Combine all patterns into a single regex (OR-ed together)
  local combined_pattern
  combined_pattern=$(IFS="|"; echo "${ALL_PATTERNS[*]}")

  CACHE_FILE=$(mktemp)
  trap 'rm -f "$CACHE_FILE"' EXIT

  # Run a single grep over the whole source directory.
  # We use -i because some of our individual patterns use -i.
  # shellcheck disable=SC2086
  grep $GREP_OPTS -i -E "$combined_pattern" "$SOURCE_DIR" > "$CACHE_FILE" 2>/dev/null || true

  # Pass 2: Execute actual searches and display results, parsing from cache.
  PASS=2
  run_all_sections

  echo
  echo "=== Search complete ==="
}

execute_searches
