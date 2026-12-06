# Module 4 Requirements: Claim Decision in Code

## Goal
Implement `decide_claim()` in `claim_rules.py` to approve, refuse, or send expense claims to manager review using three financial rules. The function must be pure Python with no AI calls, file access, or database queries—everything needed arrives as arguments, making it reliable and testable.

## Functional Requirements

### FR1: Meal Limit Check (FIN-001)
Check the claim amount against the meal limit for the employee's grade.
- **Pass condition:** Amount is at or below the grade's limit (₹1,500 for grade 1, ₹2,000 for grade 2, ₹2,500 for grade 3)
- **Example:** A ₹2,500 claim from a grade 3 employee passes; ₹2,501 goes to manager review
- **Unknown grade:** If the grade has no limit on the rule card or is empty, send to manager review

### FR2: Deadline Check (FIN-003)
Check that the expense is not older than 30 days from today (the course date).
- **Pass condition:** Today minus expense date is 30 days or less
- **Fail condition:** 31 days or older is refused under FIN-003
- **Example:** On 2026-12-09, an expense from 2026-11-09 (30 days) passes; 2026-11-08 (31 days) fails

### FR3: Duplicate Check (FIN-008)
Check whether this claim duplicates an earlier claim from the same employee.
- **Duplicate definition:** Same vendor and same expense date
- **Vendor matching:** Normalize to uppercase and collapse multiple spaces before comparing ("Cafe  Aroma" matches "CAFE AROMA")
- **Implementation:** Build a set of (normalized_vendor, date) pairs once from earlier_claims for O(1) lookup
- **Pass condition:** No match found in the set

### FR4: Decision Logic
Combine the three checks to produce a decision:
- **Approved (AUTO-001):** All three rules pass
- **Refused (FIN-008):** Duplicate found, even if other rules also fail
- **Refused (FIN-003):** Deadline fails and no duplicate found
- **Manager review:** Anything not clearly fine (over limit, unknown grade, or other unclear cases)

All three checks are always recorded in the result, even when a claim is refused.

## Guardrails

**G1: No side effects**
`decide_claim()` must be a pure function. It receives all needed data as arguments and performs no I/O:
- ❌ No AI/model calls
- ❌ No file reads
- ❌ No database queries  
- ❌ No clock access
- ✅ Only arguments: claim dict, rules dict, earlier_claims list, today date

**G2: Conservative decisions**
Anything not clearly approved must go to manager review, never to automatic approval:
- Amount one rupee over the limit → manager review
- Grade with no limit in rules → manager review
- Any unclear or edge case → manager review

This prevents the system from approving claims it cannot verify.

**G3: Duplicate priority**
When multiple rules fail, duplicates take priority over deadline failures in the `decided_by` field. This ensures obvious fraud (duplicate submission) is flagged distinctly from administrative issues (late submission).

## Testing Strategy

### Unit Tests (tests/test_module4.py)
All tests must pass without modification to the locked test file:
- Claims passing all three rules are approved with AUTO-001
- Claims exactly at limit pass; one rupee over goes to manager review
- Limits vary by grade (1, 2, 3)
- Unknown/empty grades go to manager review
- 30-day-old claims pass; 31-day-old claims are refused (FIN-003)
- Duplicates are refused (FIN-008) using normalized vendor matching
- Duplicates take priority when both duplicate and deadline fail
- Each check records what was compared and whether it passed

### Integration Tests
- File RC-14 as employee E012: should approve automatically (AUTO-001)
- All previous module tests continue passing
- `check.py` passes all validation rules

### Success Criteria
1. `uv run pytest tests/test_module4.py` - all pass
2. `uv run pytest` - all earlier module tests still pass
3. `uv run ask.py --receipt receipts/RC-14.png --as E012` then `uv run ask.py "Yes, file it" --as E012` - shows "Approved automatically (AUTO-001)"
4. `uv run check.py` - all lines pass
