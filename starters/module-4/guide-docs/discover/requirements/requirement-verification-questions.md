# Requirement Verification Questions for Module 4

## Question 1: Rule evaluation order
When multiple rules fail, which rule's ID should be reported in `decided_by`?
- A) The first rule that failed in the order they're checked
- B) The most severe rule (duplicates before deadline before meal limit)
- **C) FIN-008 if duplicate regardless of other failures, otherwise FIN-003 if deadline fails** *(Recommended: Tests show duplicate "wins over" deadline)*
- D) Other (please describe)

**Why:** The test `test_a_duplicate_wins_over_the_deadline` explicitly checks that a duplicate claim past the deadline returns "FIN-008", not "FIN-003". This tells us duplicates take priority.

[Answer]:

---

## Question 2: Vendor matching normalization
How should vendor names be normalized for duplicate detection?
- A) Convert to lowercase and remove all whitespace
- **B) Convert to uppercase, collapse multiple spaces to one, and strip leading/trailing spaces** *(Recommended: Matches the docstring example)*
- C) Case-insensitive comparison only, preserve spacing
- D) Other (please describe)

**Why:** The docstring example shows "Cafe  Aroma" (extra spaces) matching "CAFE AROMA" (uppercase, normalized spaces). This suggests converting to uppercase and normalizing spaces.

[Answer]:

---

## Question 3: Grade with no limit behavior
When a claim has an employee grade that's not in the meal_limit dictionary (empty string or unknown grade), what should happen?
- **A) Goes to manager_review with decided_by="" and FIN-001 check marked as failed** *(Recommended: Matches "anything not clearly fine" rule)*
- B) Goes to manager_review but FIN-001 check marked as passed
- C) System raises an error
- D) Other (please describe)

**Why:** The docstring says "anything not clearly fine goes to a person, never to approval" and the test confirms empty grade goes to manager_review.

[Answer]:

---

## Question 4: Date comparison for deadline
For the 30-day deadline, should it be:
- **A) Inclusive: today minus 30 days or less is valid (30 days old passes, 31 fails)** *(Recommended: Matches test and docstring)*
- B) Exclusive: today minus 29 days or less is valid
- C) Count from day after expense_date
- D) Other (please describe)

**Why:** Test shows expense from 2026-11-09 passes on 2026-12-09 (exactly 30 days), but 2026-11-08 fails (31 days).

[Answer]:

---

## Question 5: Check structure details
Each check dictionary should contain what fields?
- **A) rule_id, name, checked (string describing comparison), passed (boolean)** *(Recommended: Matches docstring and test)*
- B) rule_id, description, result, status
- C) id, check_name, details, success
- D) Other (please describe)

**Why:** The docstring specifies this exact structure and the test validates it with `check["checked"]` and `check["passed"]`.

[Answer]:

---

## Assumptions

1. **Date objects are already parsed:** The `expense_date` in the claim dict and in earlier_claims is already a string in "YYYY-MM-DD" format that needs to be parsed to `datetime.date` for comparison with the `today` parameter.

2. **Earlier claims structure:** Each item in `earlier_claims` has at least `vendor` (string) and `expense_date` (string in "YYYY-MM-DD" format).

3. **Rule execution continues after failure:** Even if FIN-001 fails, we still check FIN-003 and FIN-008 so all three checks appear in the result.

4. **Empty vendor strings:** An empty vendor string in earlier claims or the current claim is treated as a valid vendor (empty matches empty).

5. **Set lookup efficiency:** Building a set of normalized (vendor, date) tuples from earlier_claims allows O(1) duplicate checking instead of O(n) list iteration.
