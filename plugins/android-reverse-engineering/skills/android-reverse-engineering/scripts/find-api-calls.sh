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

COLLECT_MODE=true
PATTERNS=()

run_grep() {
  local pattern="$1"
  local ignore_case=""

  if [[ "$1" == "-i" ]]; then
    ignore_case="-i"
    pattern="$2"
  fi

  if [[ "$COLLECT_MODE" == true ]]; then
    PATTERNS+=("$pattern")
  else
    if [[ ! -s "$CACHE_FILE" ]]; then
        return 0
    fi
    # Use tr '\n' '\0' with xargs -0 for cross-platform compatibility
    # Pass $GREP_OPTS to preserve user/default settings
    # shellcheck disable=SC2086
    tr '\n' '\0' < "$CACHE_FILE" | xargs -0 grep $GREP_OPTS $ignore_case -E "$pattern" 2>/dev/null || true
  fi
}

execute_passes() {
  # --- Retrofit ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
    [[ "$COLLECT_MODE" == false ]] && section "Retrofit Annotations"
    run_grep '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
    [[ "$COLLECT_MODE" == false ]] && section "Retrofit Headers & Parameters"
    run_grep '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
    [[ "$COLLECT_MODE" == false ]] && section "Retrofit Base URL"
    run_grep '(baseUrl|base_url)\s*\('
  fi

  # --- OkHttp ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
    [[ "$COLLECT_MODE" == false ]] && section "OkHttp Request Building"
    run_grep '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
    [[ "$COLLECT_MODE" == false ]] && section "OkHttp URL Construction"
    run_grep '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
  fi

  # --- Volley ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
    [[ "$COLLECT_MODE" == false ]] && section "Volley Requests"
    run_grep '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
  fi

  # --- Hardcoded URLs ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
    [[ "$COLLECT_MODE" == false ]] && section "Hardcoded URLs (http:// and https://)"
    run_grep '"https?://[^"]+'
    [[ "$COLLECT_MODE" == false ]] && section "HttpURLConnection"
    run_grep '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
    [[ "$COLLECT_MODE" == false ]] && section "WebView URLs"
    run_grep '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
  fi

  # --- Auth patterns ---
  if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
    [[ "$COLLECT_MODE" == false ]] && section "Authentication & API Keys"
    run_grep -i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
    [[ "$COLLECT_MODE" == false ]] && section "Base URLs and Constants"
    run_grep -i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
  fi
}

COLLECT_MODE=true
execute_passes

if [[ ${#PATTERNS[@]} -eq 0 ]]; then
  echo "No patterns to search."
  exit 0
fi

combined_pattern=$( IFS='|'; echo "${PATTERNS[*]}" )

CACHE_FILE=$(mktemp)
trap 'rm -f "$CACHE_FILE"' EXIT

# First pass: find matching files. Extract only filenames using -l, pass GREP_OPTS to respect include rules
# Since GREP_OPTS contains -rn, passing -l will override -n and just print the filename. We strip -r so it doesn't double-recursively search. We also remove -n in case grep behaves weirdly with both. But simpler: just use grep -ilrE and append include rules.
# Wait, if GREP_OPTS changes, we want to respect it.
# Actually, the original grep opts are just `-rn --include=*.java --include=*.kt`.
# We can just extract include rules from GREP_OPTS or just use grep -ilE. Wait, xargs needs the actual files. If we just pass SOURCE_DIR and -r, grep will search recursively.
# Let's do:
# shellcheck disable=SC2086
grep -ilrE $GREP_OPTS "$combined_pattern" "$SOURCE_DIR" | sort -u > "$CACHE_FILE" 2>/dev/null || true

COLLECT_MODE=false
execute_passes

echo
echo "=== Search complete ==="
