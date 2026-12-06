# Module 4 Execution Plan

## Files to Change

### 1. `claim_rules.py` (modify)
Fill in the `decide_claim()` function with the three rule checks.

**Current state:** Contains empty function with `raise NotImplementedError`

**Changes needed:**
- Parse expense_date string to datetime.date object
- Check FIN-001: meal limit by grade
- Check FIN-003: deadline (30 days or less)
- Check FIN-008: duplicate using normalized vendor matching with a set
- Build result dict with decision, decided_by, and checks list
- Return appropriate decision based on rule outcomes

## Tests to Run

1. **Unit tests:** `uv run pytest tests/test_module4.py` - must pass all 11 tests
2. **All tests:** `uv run pytest` - ensures earlier modules still work
3. **Integration test:** File receipt RC-14 as E012 and verify AUTO-001 approval
4. **Validation:** `uv run check.py` - all lines must pass

## What Will NOT Be Done

- No changes to `claim_decision.py` (given file, already works)
- No changes to `receipt_reader.py`, `receipt_flow.py`, `claims_store.py`, `handler.py` (given files)
- No changes to `tests/test_module4.py` (locked test file)
- No changes to data files (`rule_card.csv`, `employees.csv`)
- No additional features beyond the three rules
- No extra test file (can be added if needed, but not required)

## Work Units

This is a single unit of work: implement one pure function with three rule checks. The function signature and return structure are already defined in the docstring, so this is filling in the logic to match the contract.
