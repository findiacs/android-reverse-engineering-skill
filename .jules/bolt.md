
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-07-29 - [Optimize multiple greps with two-pass architecture]
**Learning:** Running multiple `grep` searches sequentially on a large directory tree causes repetitive and expensive directory traversal and file reading.
**Action:** Use a two-pass architecture: combine all regex patterns to run a single `grep -rilZE` to cache the matching filenames into a temporary file. Then, use `xargs -0 grep` to pass only the cached files to the original sequential `grep` commands, significantly reducing I/O and process overhead. Also ensure to pass `/dev/null` as an extra argument in the `xargs grep` to guarantee file names are printed even if a single file is matched.
