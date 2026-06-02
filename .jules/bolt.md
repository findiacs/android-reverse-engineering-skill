
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-24 - [Optimize grep loops in bash]
**Learning:** Running multiple `grep` operations sequentially over an entire codebase directory structure is extremely I/O intensive. A single large combined `grep -E 'pattern1|pattern2'` followed by targeted greps against a temporary file significantly reduces execution time.
**Action:** Implement a two-pass architecture for complex search scripts. First, collect patterns into a combined regex and dump all matching lines into a `mktemp` file. Then, run the specific individual `grep` searches strictly against the smaller temporary cache. Ensure exact matches and prevent false positives on filename lines by using a constrained regex `:[0-9]+:.*(${pattern})` during the cache search. Always use `trap 'rm -f $CACHE_FILE' EXIT` to prevent leaked temporary files.
