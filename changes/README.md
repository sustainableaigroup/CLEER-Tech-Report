# Model Change Lists

`model-changes-MMYY.csv` lists every model in a release with its change from the previous version (see VERSIONING.md). It holds no per-token values.

| Column | Meaning |
|---|---|
| `model`, `kind`, `developer` | Model name, closed or open, developer |
| `status` | `new`, `re-characterized`, `re-measured` (open models), `unchanged`, or `not estimated` |
| `confidence_0926`, `confidence_1226` | Proxy confidence band, as on the CLEER Dashboard: strong (above 0.85), good (0.55 to 0.85), weaker (0.30 to 0.55), low (below 0.30); `measured` for open models; `n/a (TPU simulation)` for Gemini |
| `proxy_changes` | Open-model proxies added to or removed from the model's five nearest proxies |
| `chat_request_change`, `agentic_request_change` | Direction and size band (under 5%, 5-20%, 20-50%, over 50%) of the change in accelerator energy for the reference chat and agentic sessions (Annex B.3), new estimate against the published previous value |
| `reason` | Change records behind the change |
