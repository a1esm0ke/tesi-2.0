# Raw and provenance store

- `raw/` — untouched image-generation outputs and exports (never bundled into the app).
- `provenance/<asset>.json` — one sidecar per shipped raster: prompt, tool/model, date, raw path, post-processing script, licence, `synthetic: true`.
- Processed, optimised assets go to `tesi/tesi_fitness/assets/...` as specified in `../PLAN.md` §6.

Do not put real personal photos here. Do not ship a raster without its provenance sidecar.
