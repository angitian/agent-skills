---
description: "Navigate oversized files with symbol search instead of full reads"
trigger: model_decision
---

# Giant-File Navigation

Files over ~600 lines should not be read whole. Find the relevant symbol/section first (grep for the function/class name and call sites), then read a bounded range. Use an impact-analysis tool (callgraph script) for callers before editing.
