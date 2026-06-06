
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2025-02-12 - [Combined Regex Grep Cache in Shell Scripts]
**Learning:** Running multiple codebase-wide `grep` searches sequentially in a shell script causes massive I/O bottleneck overhead, especially when most queries match nothing.
**Action:** Implement a two-pass "collection/execution" pattern. Pass 1 collects all target regex patterns into an array. Build a combined regex (e.g., `(pattern1|pattern2)`) and run a single codebase-wide `grep` into a temporary file using `mktemp`. Pass 2 runs the individual, specific queries exclusively against that much smaller temporary cache file. Be sure to anchor the secondary queries strictly to the content section (e.g., `:[0-9]+:.*(pattern)`) to prevent false positives from filename matches inside the cached output.
