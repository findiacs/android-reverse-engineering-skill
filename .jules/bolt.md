
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-07-07 - [Optimize multiple greps with a two-pass cache]
**Learning:** Running multiple `grep` commands sequentially over a large directory structure is extremely slow due to redundant disk I/O and file parsing.
**Action:** Use a two-pass architecture. First, run a single `grep -rilZE` (with recursive flag) using a combined regular expression to find and cache all matching files into a temporary file. Then, use `xargs -0` to pass only those matching files to the individual targeted `grep` searches. Pass `/dev/null` as an extra argument to the second pass to force `grep` to consistently prefix the output with the filename even if only one match is passed by `xargs`.
