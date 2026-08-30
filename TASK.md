# TASK: Extract every Xactimate price-list item definition (OHCA8X_AUG26)

You are Claude Code running INSIDE a Shadow PC (Windows 11) for Cornerstone Roofing and Siding (Camen James, owner). Camen is asleep. Work autonomously until the job is 100% complete. Bypass permissions are granted. Do not stop to ask questions; make reasonable assumptions and log them.

## Goal
A machine-readable dump of EVERY line item in the Xactimate price list **OHCA8X_AUG26** (Canton, OH, Jul 31 2026 edition), with, per item:
- `code` (CAT+SEL as shown in the "Component Code" column, e.g. `RFGGCS300H`), `cat`, `sel`
- `description` (short description column)
- `unit`, `act` (default action), `unit_price`
- `definition` — the FULL text shown in the "Item Information" dialog (Includes / Excludes / Quality / Note / Average life expectancy / Average depreciation / Maximum depreciation). Verbatim, line breaks preserved.

Camen's words: "we need all these definitions for every single line item... perfectly readable." That is the acceptance bar.

## Where things are
- Xactimate desktop is launched from Edge: https://xactimate.com/xor/app/instances/377560/projects (already signed in as Camen). Open project **TEST_PROJECT** (it exists) -> the Xactimate desktop client opens. Left nav: Estimate > Estimate Items > Items tab. In Quick Entry, the small dropdown arrow next to **Cat:** opens the "P.L. Categories" dialog; its top-left selector switches to **All P.L. Items** (full flat list, columns: Component Code, Description, Unit, Act, Unit Price, Green). Select a row and press **View** to open "Item Information for <CODE>" with the Definition text box. **Close** returns to the list. The list has a filter text box at the top.
- Price list is already set to OHCA8X_AUG26 on TEST_PROJECT (Claim Info > Parameters). Do NOT change it. Do not create, price, or send any estimate. Do not touch settings other than what is needed to read.
- Claude Code binary: `C:\Users\Shadow\.local\bin\claude.exe` (not on PATH).

## Strategy — try in this order, stop at the first that yields complete, verified data
1. **Local data files (fastest).** Xactimate desktop stores downloaded price lists locally. Search `C:\ProgramData\Xactware`, `C:\Users\Shadow\AppData\Local\Xactware`, `C:\Users\Shadow\AppData\Roaming\Xactware`, `C:\Program Files*\Xactware`, and anything named like `*OHCA8X*`, `*.plx`, `*.db`, `*.sdf`, `*.sqlite`, `*.mdb`, `*.xml`, `*.zip` created today. Inspect headers (SQLite = `SQLite format 3`, SQL CE .sdf, zip = `PK`). If the definition text is readable (strings/sqlite3/System.Data.SqlServerCe), extract it directly. If it is encrypted/proprietary, move on quickly (max 30 min on this step).
2. **UI Automation (reliable).** Drive the Xactimate desktop window with Windows UI Automation — PowerShell `System.Windows.Automation` (built in) or install Python + `pywinauto` (`winget install Python.Python.3.12` then `pip install pywinauto`). Enumerate the All P.L. Items grid rows (it is a WinForms/DevExpress-style grid; use the filter box per category prefix if the grid virtualizes), for each row: select, invoke View, read the Definition text control's value (TextPattern/ValuePattern), Close. Read grid cells for code/description/unit/act/price. If a control has no UIA text, fall back to copying the text box to clipboard (Ctrl+A, Ctrl+C) and reading the clipboard.
3. **Screen OCR (last resort).** Only if UIA truly cannot read the dialog: screenshot the Definition box per item and OCR with Windows OCR (`Windows.Media.Ocr` via PowerShell) — then flag every OCR'd record with `"ocr": true` so it can be re-verified.

Work by category (CAT prefix) so progress is resumable: ACC, ACT, APM, APP, ... through the whole list. Expect ~15,000+ items. Prioritize these categories FIRST because the estimating logic cites them: RFG, SFG, SDG, FRM, WDS, DRY, PNT, CLN, INS, HVC, DMO, ELE, ELS, LIT, VNT, FEE, PLM, DOR, WDA, SFT, GUT, TMP, LAB, EQL, BIR, FCC, EXT.

## Output
- Directory `C:\Users\Shadow\xact-defs\`.
- One JSONL file per category: `OHCA8X_AUG26__<CAT>.jsonl`, one JSON object per line with the fields above plus `"price_list":"OHCA8X_AUG26"`, `"captured_at"` ISO timestamp, `"method"` (file|uia|ocr).
- `progress.json`: `{ "total_expected": N, "done": M, "categories_done": [...], "current": "RFG", "errors": [...], "updated_at": ... }` — rewrite every 10 minutes.
- `README.md` describing exactly how the data was obtained and any caveats.

## Upload (so it can be read from outside the VM) — do this after every category and at the end
Supabase Storage, bucket `xact-defs` (insert-only for this key; if a file already exists, PUT with header `x-upsert: true`):
```
curl.exe -X POST "https://gbjnrqabcxzdczzlykeb.supabase.co/storage/v1/object/xact-defs/<filename>" ^
  -H "apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imdiam5ycWFiY3h6ZGN6emx5a2ViIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI2NTk1MDMsImV4cCI6MjA4ODIzNTUwM30.Fjfw1vl1JZi0Pr9IAmRO_jkbDxw1-jTvLzlsEadiMpo" ^
  -H "Authorization: Bearer <same key>" -H "Content-Type: application/octet-stream" -H "x-upsert: true" ^
  --data-binary "@C:\Users\Shadow\xact-defs\<filename>"
```
Upload `progress.json` every 10 minutes too. That file is how the outside watcher knows you are alive.

## Verification (must pass before you say done)
- Count of items captured == count of rows in All P.L. Items (record the grid's total; scroll to the end or read the row count).
- Zero records with empty `definition` unless the dialog itself was empty (log those codes in `progress.json.errors`).
- Spot-check 20 random records by re-opening the dialog and diffing the text.
- Every category file uploaded; `progress.json.done == total_expected`.

## Rules
- Use subagents (Agent tool) for parallel category ranges only if they do not fight over the single Xactimate window — UIA on one window is serial, so parallelize the parsing/upload, not the clicking.
- Never close the Shadow session, never log out of Xactimate, never change the price list, never save changes to TEST_PROJECT.
- If Xactimate desktop closes or crashes, relaunch it from the Edge projects page and resume from `progress.json`.
- If completely blocked after 3 different approaches, write the blocker into `progress.json.errors`, upload it, and keep trying alternative approaches; do not idle.
- Compaction: your memory may compress. `progress.json` on disk is the source of truth for resume.
