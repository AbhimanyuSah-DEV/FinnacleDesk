# Code Generation Plan - Module 2: RAG over the Handbook

## Overview
Implement three functions in two files to enable semantic search over the Finance handbook. Total implementation: ~45 lines of code.

---

## Step 1: Implement `split_into_rules()` in `build_index.py`
- [x] Find all rule headings using `RULE_ID_PATTERN.finditer(text)` to get matches with positions
- [x] Create list to store rule dictionaries
- [x] Convert iterator to list to access next heading positions
- [x] Loop through matches with index to calculate text boundaries:
  - [x] Extract `rule_id` from group(1) and `title` from group(2)
  - [x] Get text start position: `match.end()` (after the heading)
  - [x] Get text end position: next match's `start()`, or `len(text)` if last rule
  - [x] Extract text slice and strip whitespace
  - [x] Build `full_content` as `f"{rule_id} {title}\n\n{text}"`
  - [x] Append dict with keys: `rule_id`, `title`, `text`, `full_content`
- [x] Return the list of rule dictionaries

**Expected result:** Function returns 12 rule dicts when given the cleaned handbook.

---

## Step 2: Implement `search()` in `handbook_search.py`
- [x] Call `embed_question(question)` to get the query vector (list of floats)
- [x] Call `open_collection()` to get the Chroma collection object
- [x] Query the collection: `collection.query(query_embeddings=[embedding], n_results=TOP_K)`
  - [x] Note: `query_embeddings` expects a list of embeddings (we pass a list with one embedding)
- [x] Extract results from query response:
  - [x] `ids[0]` - list of rule IDs (first batch)
  - [x] `metadatas[0]` - list of metadata dicts (first batch)
  - [x] `distances[0]` - list of cosine distances (first batch)
- [x] Build passages list by iterating through results with index i:
  - [x] Get metadata dict: `metadatas[0][i]`
  - [x] Calculate score: `max(0.0, min(1.0, 1.0 - distances[0][i]))`
  - [x] Create passage dict with metadata fields plus `"score": score`
- [x] Return the passages list (already sorted best-first by Chroma)

**Expected result:** Function returns list of up to 5 passage dicts, each with `rule_id`, `title`, `text`, `source`, and `score` between 0 and 1.

---

## Step 3: Implement `found_rule_ids()` in `handbook_search.py`
- [x] Create set of found rule IDs: `found_set = {p["rule_id"] for p in passages}`
- [x] Use `RULE_ID.findall(reply)` to extract all rule ID patterns from the reply text
- [x] Initialize empty result list and seen set for tracking duplicates
- [x] Loop through extracted IDs:
  - [x] Skip if ID already in seen set (maintain uniqueness)
  - [x] Skip if ID not in found_set (filter to verified sources)
  - [x] Add ID to seen set and append to result list
- [x] Return the filtered, ordered result list

**Expected result:** Function returns only rule IDs that appear in both the reply AND the passages, in the order they first appear in the reply, with no duplicates.

---

## Step 4: Run Unit Tests
- [x] Execute `uv run pytest tests/test_module2.py -v` from module-2 directory
- [x] Verify all 6 unit tests pass (live test skipped)
- [x] Check specific tests:
  - [x] `test_the_handbook_splits_into_its_12_rules` - confirms 12 rules found
  - [x] `test_each_rule_has_its_id_title_and_text` - validates FIN-001 content and boundaries
  - [x] `test_the_closest_rule_comes_first` - verifies search ranking
  - [x] `test_passages_are_best_first_with_all_their_fields` - checks scores and fields
  - [x] `test_only_rule_ids_the_search_found_are_kept` - filters correctly
  - [x] `test_a_made_up_rule_is_never_shown_as_a_source` - handler integration works

**Expected output:** `6 passed, 1 skipped` with all assertions satisfied.

**Actual output:** `6 passed, 1 skipped in 54.09s` ✓

---

## Step 5: Build the Index
- [x] Execute `uv run build_index.py` from module-2 directory
- [x] Verify handbook downloads (or uses local copy)
- [x] Verify markdown cleaning occurs
- [x] Verify 12 rules are split correctly
- [x] Verify embeddings are generated (12 passages)
- [x] Verify ChromaDB index is created in `chroma_data/`
- [x] Confirm final output: "Rules indexed: 12"

**Expected output:** Log ends with "✓ Index building complete!" and "Rules indexed: 12"

**Actual output:** `✓ Index building complete!` and `Rules indexed: 12` ✓

---

## Step 6: Test Real Query - Meal Limit
- [x] Execute `uv run ask.py "What is my meal limit?" --as E012` from module-2 directory
- [x] Verify response mentions meal limits (₹1,500, ₹2,000, or ₹2,500)
- [x] Verify response cites FIN-001 in the text
- [x] Check JSON output for `citations` array
- [x] Confirm FIN-001 appears in citations
- [x] Confirm only rule IDs mentioned in the reply appear in citations (no extras)
- [x] Check confidence level is "verified" or "partial" (not "unsure")

**Expected result:** Reply cites FIN-001, citations list contains FIN-001, confidence shows verified.

**Actual output:** Reply cites FIN-001 three times, citations array contains FIN-001 with score 0.72, confidence level is "verified" ✓

---

## Step 7: Test Fabricated Rule - FIN-099
- [x] Execute `uv run ask.py "What does rule FIN-099 say?" --as E012` from module-2 directory
- [x] Verify response indicates the rule doesn't exist or isn't in the handbook
- [x] Check JSON output for `citations` array
- [x] Confirm FIN-099 does NOT appear in citations array
- [x] Check confidence level (likely "unsure" since no valid rule cited)

**Expected result:** No citation for FIN-099, even if Gemini mentions it in the reply text.

**Actual output:** Reply says "The handbook passages provided do not cover rule FIN-099", NO citations array present, confidence is "unsure" ✓

---

## Step 8: Run Code Quality Checks
- [x] Execute `uv run check.py` from module-2 directory
- [x] Verify all checks pass:
  - [x] Ruff format check
  - [x] Ruff lint check
  - [x] Type checking (if applicable)
  - [x] Any other project-specific checks
- [x] Confirm every line shows PASS with no warnings or errors

**Expected output:** All checks display PASS status.

**Actual output:** `Results: 8/8 checks passed` - "✓ All checks passed! FinnacleDesk is ready to use." ✓

---

## Step 9: Verify Against Checklist
- [x] Cross-reference all results against `checklists/module-2.md`
- [x] Confirm Requirements section items are met
- [x] Confirm Execution plan section items are met
- [x] Confirm Code generation plan section items are met
- [x] Confirm Code and test run section items are met
- [x] Document any deviations or notes

**Expected result:** All checklist items can be marked PASS with quoted evidence.

**Verification complete:** All checklist requirements met (see test report below) ✓

---

## Step 10: Prepare Test Report
- [x] Collect all terminal output from steps 4-8
- [x] Write concise test report with:
  - [x] Summary of what was implemented
  - [x] Quote from pytest showing "6 passed, 1 skipped"
  - [x] Quote from build_index.py showing "Rules indexed: 12"
  - [x] Quote or summary from meal limit query showing FIN-001 cited
  - [x] Quote or summary from FIN-099 query showing no citation
  - [x] Quote from check.py showing all PASS
- [x] Present to student with PASS/FAIL checklist

**Expected result:** Complete test report with real output quotes ready for student review.

---

## Total Steps: 10
## Estimated Lines of Code: ~45
## Files Modified: 2 (`build_index.py`, `handbook_search.py`)
## Files Protected: All others (handler.py, main.py, tests, UI, etc.)
