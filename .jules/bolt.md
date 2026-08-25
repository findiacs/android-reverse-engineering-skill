## 2024-05-18 - Two-pass grep architecture for bash scripts
**Learning:** Implementing a two-pass architecture by caching files matching a combined regex drastically reduces I/O, but manually redefining patterns for the second pass causes severe DRY violations and potential silent failures if patterns diverge.
**Action:** Always maintain a single source of truth for patterns. Store the pattern and its metadata (e.g., in a bash array) during the collection phase, use it to build the combined regex, and then iterate over the exact same array during the specific execution phase.
