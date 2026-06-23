
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimizing multi-pattern grep searches over large directories]
**Learning:** Running multiple separate \`grep\` commands across a large directory is I/O bottlenecked and extremely slow. A wrapper function that forgets to use shift after consuming options (like \`-i\`) causes functional regressions.
**Action:** Use a two-pass architecture. First, collect all search patterns and combine them into a single case-insensitive regex cache \`(pattern1|pattern2)\` and run one \`grep -ilE\` pass to find matching files. Second, pipe those filenames via \`xargs\` to the individual \`grep\` commands. We measured ~5x speedup. When parsing optional flags like \`-i\` in bash wrapper functions, always use \`shift\` to avoid treating the flag as the regex pattern.
