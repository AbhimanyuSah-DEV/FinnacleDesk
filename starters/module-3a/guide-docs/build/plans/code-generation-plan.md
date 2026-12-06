# Code Generation Plan: Module 3a - The Claims Tool

## File: `finnacle_mcp_server/server.py`

Add the `get_my_expense_claims` tool after the `search_handbook` tool (after line ~38, where the comment says "Module 3a: add the get_my_expense_claims tool below this line").

### Step 1: Import csv module
- [x] Add `import csv` at the top of the file with the other imports
- [x] Add `from pathlib import Path` if not already present

### Step 2: Create the empty input model
- [x] Define a Pydantic `BaseModel` class named `GetMyExpenseClaimsInput`
- [x] Add a docstring: "The checked input of get_my_expense_claims. No fields: the tool takes no input."
- [x] Add `pass` or a comment since the class body is empty (no fields)
- [x] This enforces that the AI model cannot pass any parameters

### Step 3: Create the tool function signature
- [x] Add the `@mcp.tool()` decorator
- [x] Define function `get_my_expense_claims(ctx: Context) -> str:`
- [x] The only parameter is `ctx: Context` - no other parameters
- [x] Returns `str` (JSON string)

### Step 4: Write the tool's docstring
- [x] Write a comprehensive docstring for the AI model describing:
  - What the tool does: "Get the expense claims of the employee who is asking"
  - Input: "Takes no input. The employee is identified automatically from the request context."
  - Output format: "Returns a JSON array of expense claims"
  - Each field and its format:
    - claim_id (string, e.g. "EXP-0033")
    - employee_id (string, e.g. "E017")
    - expense_date (string, YYYY-MM-DD format)
    - vendor (string)
    - category (string)
    - amount (integer, in rupees)
    - status (string, e.g. "approved", "pending")
    - decided_by (string, empty for pending claims)
    - submitted_on (string, YYYY-MM-DD format)
  - Ordering: "Claims are ordered by expense_date, newest first"

### Step 5: Read the asker ID
- [x] Call `asker_id = asker_id_from(ctx)` using the existing helper function
- [x] The helper uses `getattr(ctx.request_context.meta, "asker_id", None)` to read from meta object (not dictionary)
- [x] Log who is asking: `logger.info("get_my_expense_claims called by %s", asker_id)`

### Step 6: Validate asker is present
- [x] Check if `asker_id is None`
- [x] If None, raise `RuntimeError("No asker_id in request metadata")`
- [x] The error message MUST contain the word "asker" (required by test)

### Step 7: Read the CSV file
- [x] Define the CSV file path: `csv_path = Path(__file__).parent.parent / "data" / "expense_claims.csv"`
- [x] Open and read the CSV file using `csv.DictReader`
- [x] Read all rows into a list to allow sorting

### Step 8: Filter claims by employee
- [x] Filter the list to include only rows where `row["employee_id"] == asker_id`
- [x] Store filtered results in a list

### Step 9: Sort claims newest first
- [x] Sort the filtered list by `expense_date` in descending order (newest first)
- [x] Use `sorted(claims, key=lambda c: c["expense_date"], reverse=True)`

### Step 10: Convert amount to integer
- [x] For each claim, convert the `amount` field from string to integer
- [x] Keep all other fields as strings (dates stay YYYY-MM-DD, empty decided_by stays empty)

### Step 11: Return as JSON
- [x] Use `json.dumps(claims, ensure_ascii=False)` to convert to JSON string
- [x] The `ensure_ascii=False` matches the pattern from `search_handbook`
- [x] Return the JSON string

### Step 12: Verify no print statements
- [x] Confirm the code uses only `logger` for logging, never `print()`
- [x] MCP protocol requires stdout to be reserved for protocol messages

## Testing Checklist After Implementation

After writing the code, verify:
- [ ] `uv run pytest tests/test_module3a.py` - all 7 tests pass
- [ ] `uv run tools_check.py --as E017` - shows only EXP-0033
- [ ] `uv run tools_check.py --as E012` - shows EXP-0031, then EXP-0027
- [ ] `uv run tools_check.py --as E999` - shows 0 claims
- [ ] `uv run check.py` - all checks pass

## Key Implementation Details

**Security:**
- Zero parameters in function signature (only `ctx`)
- Empty Pydantic model enforces no input fields
- Asker read from `ctx.request_context.meta.asker_id` using `getattr()` (object, not dict)
- Error when asker missing

**Data handling:**
- Read CSV fresh each time (no caching)
- Filter by exact employee_id match
- Sort by expense_date descending (newest first)
- Return all 9 CSV columns
- Keep dates as YYYY-MM-DD strings
- Convert amount to int
- Empty strings stay empty (decided_by for pending claims)

**Following the pattern:**
- Use existing `asker_id_from(ctx)` helper
- Log with `logger.info()` (not print)
- Return JSON string with `json.dumps(..., ensure_ascii=False)`
- Comprehensive docstring for the AI model
