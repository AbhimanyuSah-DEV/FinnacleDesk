# Requirements - Module 2: RAG over the Handbook

## Goal

Enable FinnacleDesk to answer Finance questions from the company handbook instead of Gemini's general knowledge. The desk must find relevant handbook rules using **semantic search** (meaning-based, not keyword matching), give them to Gemini as context, and show **only verified sources** - rule IDs that both the search found AND Gemini cited. This allows the Finance team to audit every answer.

## Functional Requirements

### FR1: Split Handbook into Searchable Rules
**What:** Parse the Finance handbook into 12 individual rule passages, each containing its rule ID, title, and text.

**Why:** Each rule becomes one searchable document. This granularity means search returns specific rules (like FIN-001 Meals) rather than the entire handbook.

**How it works:** The function `split_into_rules()` uses regex pattern `### \*\*([A-Z]+-\d{3}) (.+?)\*\*` to find rule headings. For each match, extract:
- `rule_id`: first capture group (e.g., "FIN-001")
- `title`: second capture group (e.g., "Meals")  
- `text`: everything from after the heading to before the next heading (or end of file), with leading/trailing whitespace stripped
- `full_content`: formatted as `"{rule_id} {title}\n\n{text}"` - this is what gets embedded

**Test:** `uv run pytest tests/test_module2.py::test_the_handbook_splits_into_its_12_rules` verifies 12 rules are found, and `test_each_rule_has_its_id_title_and_text` checks FIN-001 contains "2,500" but not "FIN-003" (proving text boundaries are correct).

---

### FR2: Semantic Search with Similarity Scores
**What:** Given a question, return the TOP_K (5) most relevant handbook passages, ranked by semantic similarity.

**Why:** Semantic search using embeddings finds rules by meaning, not just keywords. For example, "meal limit" should find FIN-001 Meals even if the question uses different words than the handbook.

**How it works:** The function `search()`:
1. Calls `embed_question(question)` to convert the question into a 768-dimension vector using Gemini's embedding model (task type: RETRIEVAL_QUERY)
2. Calls `open_collection()` to access the Chroma vector database (pre-built by `build_index.py` with RETRIEVAL_DOCUMENT embeddings)
3. Uses Chroma's `query()` method with `n_results=TOP_K` to find closest passages by cosine similarity
4. For each passage, computes `score = max(0, min(1, 1 - distance))` where distance is from Chroma's results
5. Returns list of dicts with fields: `rule_id`, `title`, `text`, `source`, `score` (sorted best-first)

**Test:** `test_the_closest_rule_comes_first` verifies FIN-003 ranks first with score > 0.99 when the fake embedder points to it. `test_passages_are_best_first_with_all_their_fields` confirms descending score order and all required fields present.

---

### FR3: Filter Citations to Verified Sources Only
**What:** From Gemini's reply, extract only rule IDs that (a) the search actually found, and (b) appear in the reply, in the order the reply first mentions them.

**Why:** Gemini sometimes "hallucinates" rule IDs (like FIN-099) that don't exist. The Finance team needs trustworthy sources, so we show only rules the search retrieved. This creates an auditable citation chain: question → search results → Gemini's answer → verified sources.

**How it works:** The function `found_rule_ids()`:
1. Uses regex `\b[A-Z]+-\d{3}\b` to find all rule ID patterns in the reply text (case-sensitive, uppercase only)
2. Preserves first-mention order while removing duplicates
3. Filters to keep only IDs that appear in `passages` list (by checking `passage["rule_id"]`)
4. Returns the filtered, ordered list

**Test:** `test_only_rule_ids_the_search_found_are_kept` verifies that if reply mentions "FIN-099 and FIN-001", but search only found [FIN-001, FIN-003], the result is ["FIN-001"]. The test `test_a_made_up_rule_is_never_shown_as_a_source` confirms handler.py correctly uses this function to prevent fake citations.

---

## Guardrails

### G1: No Fabricated Sources
**Risk:** Gemini might cite rule IDs that don't exist (e.g., FIN-099) or weren't in the search results.

**Prevention:** `found_rule_ids()` acts as a strict filter - it cross-references the reply against `passages` from the search. Only IDs present in both lists become citations. This is enforced by plain Python logic (no AI involved), making it deterministic and auditable.

**Verification:** Test `test_a_made_up_rule_is_never_shown_as_a_source` specifically checks that FIN-099 (mentioned in reply but not in search results) doesn't appear in citations.

---

### G2: Accurate Rule Boundaries
**Risk:** If text extraction is wrong, one rule might "swallow" the next rule's content, causing search to return incorrect passages.

**Prevention:** The splitting logic explicitly stops each rule's text at the next `###` heading. The pattern matches headings at line start, and text extraction uses string slicing between consecutive heading positions.

**Verification:** Test `test_each_rule_has_its_id_title_and_text` verifies FIN-001's text contains its own content ("2,500") but not FIN-003's heading, proving boundaries are respected.

---

### G3: Score Fidelity
**Risk:** Scores outside [0, 1] could confuse the confidence rating system in handler.py.

**Prevention:** Score calculation uses `max(0, min(1, 1 - distance))` to clamp values. Even if floating-point arithmetic produces 1.0000001 or -0.0000001, the result stays within bounds.

**Verification:** Test `test_passages_are_best_first_with_all_their_fields` asserts `all(0.0 <= s <= 1.0 for s in scores)`.

---

### G4: Preserve Given Infrastructure
**Risk:** Modifying existing helpers, download logic, or embedding code could break Module 1 functionality or integration with future modules.

**Prevention:** Only implement the three specified functions (`split_into_rules`, `search`, `found_rule_ids`). All other code remains unchanged, including:
- Download and cleaning logic in `build_index.py`
- Embedding generation in `embed_passages()`
- Handler.py's integration logic
- Test file `tests/test_module2.py`

**Verification:** Module checklist explicitly requires no changes to given parts. Code review confirms only the three functions are modified.

---

## How Requirements Will Be Tested

| Requirement | Test Method | Expected Result |
|-------------|-------------|-----------------|
| FR1: Handbook splits into 12 rules | `pytest tests/test_module2.py::test_the_handbook_splits_into_its_12_rules` | PASSED - 12 unique rule IDs found |
| FR1: Rule boundaries correct | `pytest tests/test_module2.py::test_each_rule_has_its_id_title_and_text` | PASSED - FIN-001 has "2,500", no "FIN-003" |
| FR2: Search returns best-first | `pytest tests/test_module2.py::test_the_closest_rule_comes_first` | PASSED - FIN-003 first, score > 0.99 |
| FR2: Scores and fields valid | `pytest tests/test_module2.py::test_passages_are_best_first_with_all_their_fields` | PASSED - descending scores, all in [0,1], all fields present |
| FR3: Filter to found IDs only | `pytest tests/test_module2.py::test_only_rule_ids_the_search_found_are_kept` | PASSED - returns ["FIN-001"], not FIN-099 |
| G1: No fabricated sources | `pytest tests/test_module2.py::test_a_made_up_rule_is_never_shown_as_a_source` | PASSED - citations exclude FIN-099 |
| Integration: Index builds | `uv run build_index.py` | Output ends with "Rules indexed: 12" |
| Integration: Real query works | `uv run ask.py "What is my meal limit?" --as E012` | Cites FIN-001, only rules mentioned |
| Integration: Fake ID rejected | `uv run ask.py "What does rule FIN-099 say?" --as E012` | No citation for FIN-099 |
| Code quality | `uv run check.py` | All checks PASS |

---

## Summary

This module implements the **retrieval** step of RAG: split the handbook into searchable chunks, find relevant chunks by semantic similarity, and filter AI citations to verified sources only. The result is a Finance help desk where every answer can be traced back to specific, real handbook rules - critical for compliance and auditability.

**Word count:** ~1,100 words (acceptable for a single-deliverable module with clear test coverage)
