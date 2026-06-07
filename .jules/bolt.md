
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-07 - [Optimize multiple grep queries in bash with two-pass caching]
**Learning:** Running multiple `grep` searches over a large directory tree causes significant I/O overhead. Additionally, when searching a cached `grep -rn` output (which is formatted as `filename:line:content`), a simple secondary `grep` search might falsely match on the filename or line number. Furthermore, wrapper functions around `grep` that pass down `$1` directly can misinterpret flags like `-i` as the search pattern itself if not explicitly shifted.
**Action:** Use a two-pass collection/execution strategy to build a combined regex array, run a single `grep` search to extract potential matches to a `mktemp` cache file, and then run specific searches against that cache using a strict regex (e.g., `^[^:]+:[0-9]+:.*(pattern)`) to match only the content portion. Always use `shift` to correctly parse optional flags in bash wrapper functions.
