
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-14 - [Optimize repeated grep I/O with caching]
**Learning:** Running multiple `grep` commands across a large directory tree incurs significant I/O overhead as the filesystem is traversed and files are read repeatedly.
**Action:** Use a two-pass approach: build a combined regex dynamically from search patterns to perform a single `grep` pass over the directory. Save the output to a temporary file (`mktemp`), and then run the specific queries against this smaller cache file, constraining the regex with `:[0-9]+:.*(pattern)` to prevent false positives on filenames and line numbers.
