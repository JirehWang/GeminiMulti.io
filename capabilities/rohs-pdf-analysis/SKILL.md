---
name: rohs-pdf-analysis
description: Extract, audit, and judge RoHS PDF test reports, including scanned or multi-report PDFs, substance results, report metadata, confidence, and Excel output. Use when analyzing RoHS/IEC 62321/2011-65-EU/2015-863 laboratory PDFs or converting them into auditable structured results.
---

# RoHS PDF Analysis

Analyze laboratory PDF reports and produce an evidence-backed RoHS workbook under the global routing contract, with Hydrogen-only execution and an independent acceptance process. Carbon controls the task, defines the global validation tier, and supplies the normalized gates and artifacts. The default execution runtime uses the `hydrogen` model role with `agent_type: worker` and `reasoning_effort: low`, subject to the global Hydrogen eligibility guard. Resolve that role through the central model registry before dispatch and record the returned model ID in the packet. If Hydrogen is not eligible or cannot be dispatched, stop and report a `dispatch blocker`; this capability must not select another executor. A completed Hydrogen result enters the independent acceptance process using the `neon` model role at `reasoning_effort: max`, resolved through the same central registry.

This skill supplies RoHS domain gates only. It must not define or implement a local validation-tier engine. The global normalizer owns the tier and injects the effective `tier`, `gates`, and `artifacts` contract before execution.

## Hydrogen execution contract

The bounded Hydrogen handoff must include:

- absolute paths of the PDF inputs;
- the required output workbook path and sheet format;
- permission to use the bundled extractor and OCR;
- the requirement to review OCR anomalies, including decimal-point and table-column errors;
- the requirement to fill `RoHS_Result`, `Extraction_Audit`, and `PDF_Inventory`;
- a completion report listing processed files, decisions, unresolved cases, and output path.

After execution, verify only the completion signal, output path, workbook existence/readability, expected sheet names, and that the worker report lists all inputs. Do not independently re-extract or re-judge normal records.

## Core rule: Hydrogen performs the delegated judgment

Hydrogen performs report classification, field repair, OCR review, and compliance decisions within the delegated task. Do not call unrelated external model providers or read or copy API keys from `.env` files. Carbon/驗證流程 only verifies delegation completion and output integrity unless an exception requires escalation.

For every uncertain record:

1. Decide whether the document is RoHS-related from directive wording, restricted-substance tables, lab/test context, and report purpose.
2. Verify report number, date, laboratory, sample/part, and each of the 10 restricted substances against nearby page evidence.
3. Normalize `n.d.`, `not detected`, `pass`, `<limit`, numeric values, units, and obvious OCR spacing errors without inventing missing values.
4. Mark unresolved fields as unknown and explain the evidence gap in notes.
5. Decide compliance only when the report covers the applicable restricted substances and every reported value is within the stated limit or explicitly compliant. Otherwise use an indeterminate outcome and state why.
6. Record the reasoning, source page(s), confidence, and any correction in the audit output.

### OCR and token-saving safeguard

Use OCR as the normal first-pass extractor. Hydrogen owns both the OCR review and the report judgment for this delegated task. Do not split the same report into separate Codex analysis work. Apply deterministic rules first:

- accept clear `ND`/`N.D.`/`Not Detected` values;
- accept explicit laboratory `Pass`/`Comply` conclusions when the required RoHS items are present;
- accept numeric values that have a clear result/limit column mapping and are plainly below the report limit;
- record an anomaly for the acceptance process or domain gate only for these cases: missing results, conflicting extraction methods, values near a limit, suspicious decimal/column mapping, garbled OCR, or a report conclusion that conflicts with the table.

When review is triggered, Hydrogen inspects only the relevant page/table crop and field, not the entire report. OCR can drop decimal points or merge columns (for example `4.61` versus `461`), so a suspicious numeric field must be checked against the source image before finalizing it. Record the corrected value and page in the audit notes.

## Workflow

1. Identify the input PDFs. For a folder, use the bundled script with `--input`; for selected files, pass repeated `--file` arguments.
2. Dispatch the bounded task to Hydrogen with the normalized global tier/gates/artifacts contract.
3. Run the local deterministic extractor:

   ```powershell
   python scripts/rohs_pdf_extract.py --input <pdf-folder> --output <output.xlsx>
   ```

   The script writes per-PDF JSON to `intermediate_json` and an initial workbook to `outputs` unless explicit paths are supplied.

4. Inspect the extracted JSON and source PDF pages for records with low text, fallback/OCR flags, split report numbers, missing results, contradictory values, or low confidence; include exceptions in the Hydrogen handoff.
5. Dispatch the complete review to Hydrogen. Preserve original evidence and distinguish extracted facts from interpretation in the requested workbook.
6. Validate only that every input PDF has a delegated record, no API key was exposed, and the workbook opens successfully.

## Substance checklist

Check Lead, Mercury, Cadmium, Hexavalent Chromium, PBBs, PBDEs, DEHP, BBP, DBP, and DIBP. Use the report's own limits when present; do not silently substitute a regulatory limit when the report does not state one.

## Failure handling

- For image-only PDFs, use available local OCR/PDF fallback tools, then inspect the rendered page evidence.
- For multi-report PDFs, split by report number/page group and retain the original file plus page range.
- For conflicting extraction methods, prefer clearly rendered table evidence and document the conflict.
- Never infer a pass from an empty cell, a missing table, or a generic declaration alone.

## Bundled resource

- `scripts/rohs_pdf_extract.py`: local deterministic extractor and Excel first-pass generator. It has no model API path and does not read `.env` API keys; the routed Hydrogen worker handles review and judgment.
