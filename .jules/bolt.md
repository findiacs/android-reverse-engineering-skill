
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-16 - [Two-pass grep optimization for large directories]
**Learning:** Running multiple `grep` commands sequentially over a large directory tree containing thousands of files causes massive redundant I/O and process-forking overhead.
**Action:** Implement a two-pass architecture. First, dynamically construct a single, combined case-insensitive regular expression from all required search patterns. Execute a single `grep -ilE` pass to cache a null-delimited list of files containing any potential matches to a temporary file. Then, use `xargs -0` along with explicitly passing `/dev/null` (to preserve multi-file output formatting like filenames) to execute the specific, targeted `grep` commands only on the subset of files that matched the first pass. This reduces I/O substantially and was measured to reduce execution time by over 85% on large decompiled datasets.
