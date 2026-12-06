# Requirement Verification Questions - Module 2

## Questions for Student Review

### Q1: Rule Text Boundaries
When splitting the handbook into rules, should the rule's text include the heading itself (e.g., "### **FIN-001 Meals**"), or only the content that follows it?

**Options:**
- A. Include the heading in the text field (Recommended ✓)
- B. Exclude the heading from the text field
- C. Store heading separately but not in text
- D. Other (please describe)

**Recommendation:** B - The docstring says "text runs from the end of its heading", and `full_content` is defined as `f"{rule_id} {title}\n\n{text}"`, which means the heading components are added separately. This keeps text clean for search.

[Answer]:See i want the rule to be mentioned while giving the result

---

### Q2: Whitespace and Empty Lines
When extracting rule text, how should we handle leading/trailing whitespace and multiple blank lines between rules?

**Options:**
- A. Keep all whitespace exactly as in the source (Recommended ✓)
- B. Strip leading/trailing whitespace, preserve internal spacing
- C. Normalize all whitespace to single spaces
- D. Other (please describe)

**Recommendation:** B - The docstring says "with spaces trimmed", which means strip() on the extracted text. This gives clean text for embedding while preserving paragraph structure within the rule.

[Answer]:b

---

### Q3: Score Calculation Edge Cases
When calculating the score as "1 minus cosine distance", what should we do if the calculation yields a value outside [0, 1]?

**Options:**
- A. Clamp to [0, 1] using max(0, min(1, score)) (Recommended ✓)
- B. Raise an error if out of range
- C. Return the raw value regardless
- D. Other (please describe)

**Recommendation:** A - The requirement explicitly states "kept between 0 and 1". Floating-point precision could theoretically give us 1.0000001 or -0.0000001, so clamping ensures we meet the spec.

[Answer]:A

---

### Q4: Rule ID Matching in Replies
When finding rule IDs in Gemini's reply, should we match them case-sensitively?

**Options:**
- A. Case-sensitive only (FIN-001 matches, fin-001 doesn't) (Recommended ✓)
- B. Case-insensitive (fin-001 also matches)
- C. Match with or without hyphens
- D. Other (please describe)

**Recommendation:** A - The pattern `RULE_ID` is `\b[A-Z]+-\d{3}\b` (capital letters only), and handbook examples show uppercase. Gemini should return properly formatted IDs, and we should validate them strictly.

[Answer]:A

---

### Q5: Duplicate Rule IDs in Reply
If Gemini mentions the same rule ID multiple times (e.g., "FIN-001 says X. Also per FIN-001..."), should it appear once or multiple times in the citations list?

**Options:**
- A. Each rule ID appears only once, first occurrence wins (Recommended ✓)
- B. Include duplicates in order mentioned
- C. Remove duplicates but maintain original order
- D. Other (please describe)

**Recommendation:** A - The docstring says "in the order the reply first names them", and the UI shows "citations" as a list of unique sources. Each source appears once, ordered by first mention.

[Answer]:A

---

### Q6: Empty Search Results
If the handbook search returns no passages (empty index or catastrophic failure), what should `found_rule_ids()` return?

**Options:**
- A. Empty list [] (Recommended ✓)
- B. Raise an exception
- C. Return all IDs mentioned in reply
- D. Other (please describe)

**Recommendation:** A - If passages is empty, there are no found rule IDs, so the function logically returns []. The handler already has fallback logic for when the index doesn't exist.

[Answer]:A

---

## Assumptions

Based on the module prompt, test file, and existing code, I'm making these assumptions:

1. **The handbook structure is fixed**: Each rule starts with `### **RULE-ID Title**` format, and rules are sequential in the document.

2. **Chroma returns cosine distances**: The collection uses `"hnsw:space": "cosine"`, so `query()` returns distances in the `distances` field, not similarities.

3. **TOP_K is fixed at 5**: The constant `TOP_K = 5` in handbook_search.py defines how many passages to return.

4. **Rule IDs are unique**: Each rule ID appears exactly once in the handbook (no duplicates like two FIN-001 sections).

5. **The text between headings is the rule content**: Everything from after one `### **` heading to before the next `###` heading (or end of file) belongs to that rule.

6. **Gemini's reply is plain text**: The reply field in handler is a string, not structured data, so we use regex to find rule IDs.

Please confirm these assumptions are correct, or let me know what needs adjustment.
