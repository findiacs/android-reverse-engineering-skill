
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-05-18 - [Optimize multi-grep search in bash scripts]
**Learning:** Running many small recursive `grep` commands over a large directory structure is extremely slow due to the overhead of searching all files multiple times.
**Action:** Implement a two-pass architecture. First pass: use `grep -rilZE` with a combined regex (joining all patterns with `|`) to cache a list of files that match *any* pattern. Second pass: iterate the original searches, but run `grep` ONLY on the cached file list via `xargs -0 grep`, ignoring the recursive flag. Apply original include/exclude filters to both passes to maintain correctness and prevent searching binaries.
