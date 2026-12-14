# Reference Implementation

## 1. Locate Errors
- Use `read` to load the file.
- Apply a series of regex patterns to detect common issues:
  - Misspelled words: `\b\w{2,}\b` (simple word boundary)
  - Incorrect prepositions: look for "sent the" → "sent to", "failed commands do not fail" → "failed commands do not cause ... to fail"
  - Redundant phrasing: replace "do not fail the transaction" with "do not cause the transaction to fail"

## 2. Apply Edits
- Each correction is a targeted `oldText → newText` replacement.
- Preserve Org‑mode syntax (`*`, `+`, `=`, `#+title:`) by only editing text nodes.
- Keep line breaks as‑is; Org treats them as irrelevant.

## 3. Validation
- Re‑read the file after edits.
- Optionally run a linter or simple syntax check to ensure Org structure remains valid.

## 4. Batch Processing
- Accept a list of file paths.
- Loop through each file, apply the same correction rules.
- Output a summary of files edited and errors fixed.

## 5. Extensibility
- Write custom JavaScript scripts in the `scripts/` folder.
- Use Node.js to read files, apply regex‑based fixes, and write back.
- Example script `fix-typos.js` demonstrates a basic typo‑correction pipeline.