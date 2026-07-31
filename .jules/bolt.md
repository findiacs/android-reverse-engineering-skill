
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2026-07-31 - [Optimize grep searching over large directories]
**Learning:** Running multiple `grep -r` commands on a large directory is inefficient. Furthermore, passing an explicit `-i` to a shell function wrapping grep can cause grep to treat the `-i` flag as the search pattern itself if not explicitly shifted/handled, causing searches to fail silently!
**Action:** Use a two-pass architecture. Generate a combined regex, use `grep -rilZE` to populate a cache file of potentially matching files, and then execute individual searches using `xargs -0 grep ... /dev/null < "$CACHE_FILE"`. Also, explicitly pass `/dev/null` to ensure `grep` formats the output consistently with filenames.
