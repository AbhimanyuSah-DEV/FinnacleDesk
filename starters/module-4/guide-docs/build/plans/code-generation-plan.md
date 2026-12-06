# Code Generation Plan: decide_claim()

## Implementation Steps

- [x] **Step 1:** Parse the expense_date string from the claim to a `datetime.date` object for comparison with `today`

- [x] **Step 2:** Build the duplicate detection set by iterating through `earlier_claims` and creating (normalized_vendor, expense_date) tuples, where normalized_vendor is uppercase with collapsed spaces

- [x] **Step 3:** Implement FIN-001 meal limit check
  - Get the limit for the employee's grade from `rules["meal_limit"]`
  - If grade not in limits or grade is empty, mark as failed
  - Compare claim amount against limit (at or below passes)
  - Create check dict with rule_id, name, checked description (formatted with rupee amounts), and passed boolean

- [x] **Step 4:** Implement FIN-003 deadline check
  - Calculate age: `today - expense_date` in days
  - Compare against `rules["max_age_days"]` (30 days or less passes)
  - Create check dict with what was compared and result

- [x] **Step 5:** Implement FIN-008 duplicate check
  - Normalize current claim's vendor (uppercase, collapsed spaces)
  - Look up (normalized_vendor, expense_date) in the duplicate set
  - Create check dict recording the duplicate search result

- [x] **Step 6:** Determine decision and decided_by based on rule outcomes
  - If duplicate found (FIN-008 failed): decision="refused", decided_by="FIN-008"
  - Else if deadline failed (FIN-003 failed): decision="refused", decided_by="FIN-003"
  - Else if meal limit failed or no limit for grade (FIN-001 failed): decision="manager_review", decided_by=""
  - Else if all three passed: decision="approved", decided_by="AUTO-001"

- [x] **Step 7:** Build and return result dict with decision, decided_by, and checks list containing all three check dicts

- [x] **Step 8:** Run `uv run pytest tests/test_module4.py` and verify all tests pass

- [x] **Step 9:** Run `uv run pytest` to ensure all earlier module tests still pass

- [x] **Step 10:** Run integration test with RC-14 receipt and verify AUTO-001 approval

- [x] **Step 11:** Run `uv run check.py` and verify all lines pass

## Helper Function (if needed)

Consider a small helper to format rupee amounts consistently:
```python
def _rupees(amount: float) -> str:
    return f"₹{amount:,.0f}" if float(amount).is_integer() else f"₹{amount:,.2f}"
```

## Duplicate Detection Strategy

The duplicate check uses a set for O(1) lookup efficiency:
1. Build set once at the start: `{(normalize(claim["vendor"]), claim["expense_date"]) for claim in earlier_claims}`
2. Each check is a single `in` operation on the set
3. Normalization function: `lambda v: " ".join(v.upper().split())` - converts to uppercase and collapses whitespace

This approach scales well: with 1,000 earlier claims, checking is instant rather than iterating through all 1,000 for each new claim.
