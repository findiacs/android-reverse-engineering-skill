
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps with two-pass architecture]
**Learning:** Running multiple recursive directory scans (`grep -r`) on a large source tree for different regex patterns causes severe disk I/O bottlenecks and performance issues. Additionally, failing to handle optional flags like `-i` when wrapping `grep` in bash functions can lead to bugs where the flag is interpreted as the search pattern.
**Action:** Implement a two-pass architecture for multiple greps: first, collect all regex patterns and run a single `grep -rilZE` to cache matched files in a temporary file. Then, use `xargs -0 grep` on this cache file for individual patterns. Ensure the wrapper function iterates and shifts arguments correctly to separate flags from the search pattern.
