
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-27 - [Optimize multiple sequential greps]
**Learning:** Running many independent \`grep\` commands sequentially over a large directory containing thousands of files (e.g., decompiled Java source code) results in significant process and I/O overhead.
**Action:** Implement a two-pass "regex caching" architecture. First, collect all individual search patterns into a single combined regex. Run one case-insensitive \`grep -lZ\` over the entire directory to find the subset of files that match *any* pattern. Second, use \`xargs\` to run the individual \`grep\` commands *only* on that pre-filtered list of files. This drastically reduces I/O while preserving native grep flags and formatting.
