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

declare -a COMMAND_LABELS=()
declare -a COMMAND_OPTS=()
declare -a COMMAND_PATTERNS=()

section() {
  echo
  echo "==== $1 ===="
  echo
}

add_search() {
  local label="$1"
  shift
  local opts=""
  if [[ "$1" == "-i" ]]; then
    opts="-i"
    shift
  fi
  local pattern="$1"
  COMMAND_LABELS+=("$label")
  COMMAND_OPTS+=("$opts")
  COMMAND_PATTERNS+=("$pattern")
}

# --- Retrofit ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_RETROFIT" == true ]]; then
  add_search "Retrofit Annotations" '@(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS|HTTP)\s*\('
  add_search "Retrofit Headers & Parameters" '@(Headers|Header|Query|QueryMap|Path|Body|Field|FieldMap|Part|PartMap|Url)\s*\('
  add_search "Retrofit Base URL" '(baseUrl|base_url)\s*\('
fi

# --- OkHttp ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_OKHTTP" == true ]]; then
  add_search "OkHttp Request Building" '(Request\.Builder|HttpUrl|\.newCall|\.enqueue|addInterceptor|addNetworkInterceptor)'
  add_search "OkHttp URL Construction" '(\.url\s*\(|\.addQueryParameter|\.addPathSegment|\.scheme\s*\(|\.host\s*\()'
fi

# --- Volley ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_VOLLEY" == true ]]; then
  add_search "Volley Requests" '(StringRequest|JsonObjectRequest|JsonArrayRequest|ImageRequest|RequestQueue|Volley\.newRequestQueue)'
fi

# --- Hardcoded URLs ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_URLS" == true ]]; then
  add_search "Hardcoded URLs (http:// and https://)" '"https?://[^"]+'
  add_search "HttpURLConnection" '(openConnection|setRequestMethod|HttpURLConnection|HttpsURLConnection)'
  add_search "WebView URLs" '(loadUrl|loadData|evaluateJavascript|addJavascriptInterface|WebViewClient|WebChromeClient)'
fi

# --- Auth patterns ---
if [[ "$SEARCH_ALL" == true || "$SEARCH_AUTH" == true ]]; then
  add_search "Authentication & API Keys" -i '(api[_-]?key|auth[_-]?token|bearer|authorization|x-api-key|client[_-]?secret|access[_-]?token)'
  add_search "Base URLs and Constants" -i '(BASE_URL|API_URL|SERVER_URL|ENDPOINT|API_BASE|HOST_NAME)'
fi

if [[ ${#COMMAND_PATTERNS[@]} -gt 0 ]]; then
  combined_pattern=$(IFS="|"; echo "${COMMAND_PATTERNS[*]}")

  tmpfile=$(mktemp)
  trap "rm -f '$tmpfile'" EXIT

  # Pass 1: Find matching files
  grep -ilZE $GREP_OPTS "$combined_pattern" "$SOURCE_DIR" 2>/dev/null > "$tmpfile" || true

  # Pass 2: Execute specific searches only on matching files
  for i in "${!COMMAND_PATTERNS[@]}"; do
    label="${COMMAND_LABELS[$i]}"
    opts="${COMMAND_OPTS[$i]}"
    pattern="${COMMAND_PATTERNS[$i]}"

    section "$label"
    if [[ -s "$tmpfile" ]]; then
      # shellcheck disable=SC2086
      xargs -0 grep $GREP_OPTS $opts -E "$pattern" /dev/null < "$tmpfile" 2>/dev/null || true
    fi
  done
fi

echo
echo "=== Search complete ==="