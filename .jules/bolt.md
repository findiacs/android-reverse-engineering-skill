
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-24 - [Optimize multiple recursive grep passes]
**Learning:** Running multiple recursive `grep` commands across a large directory structure (e.g., searching for different API call patterns) causes significant I/O overhead and redundant disk reads.
**Action:** Use a two-pass architecture: build a combined regex of all target patterns, perform a single recursive `grep` pass to extract potentially matching lines into a temporary cache file (`mktemp`), and then run the specific `grep` queries against this much smaller cache file. Ensure subsequent queries use strictly constrained regex (e.g., `:[0-9]+:.*($pattern)`) to avoid false positive matches on cached filenames.
