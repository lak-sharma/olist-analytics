# Transformation Log

**Format:** Structured transformation register with execution status and validation fields.  
**Important:** The presence of transformation SQL is not proof that it was executed. All rules below are classified as pending or requiring investigation unless a file-level observation is explicitly stated.

The authoritative structured register is `transformation_log.csv`.

## Transformation record fields
| Source field | Problem found | Rule | Validation | Decision owner/date |
|---|---|---|---|---|
| timestamp columns | Empty string / parse failure | Convert empty string to NULL; parse to timestamp | Count NULLs and compare parse failures | Fill after profiling |
| numeric field | Text that fails numeric cast | Investigate value; do not silently coerce | Invalid-value query before cast | Fill after profiling |
| category | Missing translation | Left join translation; preserve original category | Count untranslated categories | Fill after profiling |

## Status interpretation
- `COMPLETED`: execution and validation evidence exist.
- `PARTIALLY COMPLETED`: some, but not all, steps are evidenced.
- `PENDING`: intended logic exists but execution/validation is not evidenced.
- `FAILED`: an execution failure is recorded.
- `REQUIRES INVESTIGATION`: an anomaly is observed and must be understood before deciding on a rule.

No transformation in the supplied archive can be marked `COMPLETED` with end-to-end execution evidence. The CSV-level observations are included in the structured log.
