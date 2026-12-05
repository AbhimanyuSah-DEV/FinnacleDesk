# Execution Plan - Module 2: RAG over the Handbook

## Overview

Implement three functions to enable retrieval-augmented generation (RAG) for FinnacleDesk. All other code remains unchanged - we're filling in the blanks in an existing architecture.

## Files to Modify

### 1. `build_index.py` - Function: `split_into_rules(text)`
**Lines:** ~55-65 (replace `raise NotImplementedError`)

**What it does:** Parse cleaned handbook markdown into a list of rule dictionaries.

**Implementation approach:**
- Use `RULE_ID_PATTERN.finditer(text)` to find all rule headings with their positions
- For each match, extract `rule_id` (group 1) and `title` (group 2)
- Calculate text boundaries: from match.end() to next match.start() (or end of text for last rule)
- Extract and strip the text content
- Build `full_content` as `f"{rule_id} {title}\n\n{text}"`
- Return list of dicts with keys: `rule_id`, `title`, `text`, `full_content`

**Edge cases handled:**
- Last rule: text extends to end of string
- Whitespace: use `.strip()` on extracted text
- Empty rules: should not occur in handbook, but won't break code

---

### 2. `handbook_search.py` - Function: `search(question)`
**Lines:** ~54-62 (replace `raise NotImplementedError`)

**What it does:** Return TOP_K closest handbook passages to the question.

**Implementation approach:**
- Call `embed_question(question)` to get query vector
- Call `open_collection()` to get Chroma collection
- Use `collection.query(query_embeddings=[embedding], n_results=TOP_K)` 
- Chroma returns: `ids`, `metadatas`, `distances` (all as lists of lists)
- For each result at index i:
  - Extract metadata: `metadatas[0][i]` contains `rule_id`, `title`, `text`, `source`
  - Calculate score: `max(0.0, min(1.0, 1.0 - distances[0][i]))`
  - Build passage dict with all fields plus score
- Return list of passage dicts (already sorted best-first by Chroma)

**Edge cases handled:**
- Score clamping ensures [0, 1] range
- Empty results: returns empty list (Chroma handles gracefully)

---

### 3. `handbook_search.py` - Function: `found_rule_ids(reply, passages)`
**Lines:** ~65-71 (replace `raise NotImplementedError`)

**What it does:** Filter reply's rule IDs to only those the search found, preserving first-mention order.

**Implementation approach:**
- Create set of found IDs: `{p["rule_id"] for p in passages}`
- Use `RULE_ID.findall(reply)` to extract all rule ID patterns from reply text
- Iterate through matches, building result list:
  - Skip if ID already seen (maintain uniqueness)
  - Skip if ID not in found set (filter to verified sources)
  - Otherwise add to result
- Return ordered, filtered list

**Edge cases handled:**
- Duplicate IDs in reply: first occurrence wins
- Fabricated IDs: filtered out by checking against passages
- Empty passages: returns empty list (no IDs are "found")
- No matches in reply: returns empty list

---

## Tests to Run

### Unit Tests (no API key needed)
```bash
uv run pytest tests/test_module2.py -v
```

**Expected:** All tests PASS except `test_live_the_meal_question_finds_fin_001` (skipped by default).

**What they verify:**
1. Handbook splits into 12 rules
2. Rule text boundaries correct (FIN-001 has "2,500", not "FIN-003")
3. Search returns best-first with score > 0.99 for exact match
4. All passage fields present and scores in [0, 1]
5. Only found rule IDs kept
6. Handler integration: FIN-099 never appears as citation

---

### Integration Tests (API key required)

**Build the index:**
```bash
uv run build_index.py
```
**Expected:** Ends with "Rules indexed: 12"

**Query with real Gemini:**
```bash
uv run ask.py "What is my meal limit?" --as E012
```
**Expected:** Reply cites FIN-001; citations list shows only FIN-001 (or other rules Gemini mentions)

**Reject fabricated rule:**
```bash
uv run ask.py "What does rule FIN-099 say?" --as E012
```
**Expected:** No citation for FIN-099 in the response (confidence likely "unsure")

**Code quality:**
```bash
uv run check.py
```
**Expected:** All lines show PASS

---

## What We Will NOT Do

**No changes to:**
- Download or cleaning logic in `build_index.py`
- Embedding generation (`embed_passages()` function)
- Chroma index structure or settings
- `handler.py` integration logic
- `main.py`, `ask.py`, or UI components
- Test file `tests/test_module2.py`
- Dependencies in `pyproject.toml` (keep `chromadb==1.5.9`)

**No additional features:**
- No query rewriting or expansion
- No re-ranking of search results
- No confidence threshold adjustments
- No additional metadata fields
- No logging beyond what exists

**Rationale:** The module scope is tightly defined - implement the three functions as specified. The existing architecture handles everything else. Additional features would be module scope creep and could interfere with future modules.

---

## Work Breakdown

This is a single unit of work (all three functions are interdependent and small):

1. Implement `split_into_rules()` in `build_index.py` (~15 lines)
2. Implement `search()` in `handbook_search.py` (~20 lines)
3. Implement `found_rule_ids()` in `handbook_search.py` (~10 lines)
4. Run unit tests to verify correctness
5. Build index and run integration tests
6. Run `check.py` for code quality

**Estimated total:** ~45 lines of new code across 2 files.

---

## Success Criteria

Module complete when all five conditions are met with real output:

1. ✅ `uv run pytest tests/test_module2.py` → "6 passed" (live test skipped)
2. ✅ `uv run build_index.py` → ends with "Rules indexed: 12"
3. ✅ `uv run ask.py "What is my meal limit?" --as E012` → cites FIN-001, citations list valid
4. ✅ `uv run ask.py "What does rule FIN-099 say?" --as E012` → no FIN-099 citation
5. ✅ `uv run check.py` → all checks PASS

Each criterion will be verified with quoted terminal output before marking complete.
