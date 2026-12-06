# Execution Plan: Module 3a - The Claims Tool

## Files to Change

### 1. `finnacle_mcp_server/server.py` (modify)
Add the `get_my_expense_claims` tool after the `search_handbook` tool. This is the only production file that changes.

**What to add:**
- A Pydantic model with no fields to validate the empty input
- The `@mcp.tool()` decorated function `get_my_expense_claims`
- Logic to read the asker from `ctx.request_context.meta.asker_id`
- CSV reading and filtering logic for `data/expense_claims.csv`
- Sorting by expense_date in descending order
- Error handling for missing asker

**Pattern to follow:**
The existing `search_handbook` tool shows the correct pattern:
- Uses `Context` parameter
- Calls `asker_id_from(ctx)` to read who is asking
- Has a Pydantic input model (ours will have zero fields)
- Has a detailed docstring describing what it returns
- Logs to `logger` (stderr), never uses `print()`
- Returns JSON string using `json.dumps()`

## Files NOT to Change

These files are given and already work correctly:

- `mcp_runtime.py` - Already passes asker_id in request metadata
- `handler.py` - Already calls the MCP server correctly
- `tests/test_module3a.py` - Locked tests; must not be modified
- `data/expense_claims.csv` - Given data file
- `data/employees.csv` - Given data file
- Any other files in the project

## Testing Strategy

### Unit Tests (provided)
Run `uv run pytest tests/test_module3a.py` to verify:
1. Tool exists in MCP server
2. Employees see only their own claims
3. Claims sorted newest first by expense_date
4. All 8 fields present in correct format
5. Tool takes zero inputs
6. Missing asker causes error with word "asker"
7. Unknown employees get empty list

### Integration Tests (command-line)
- `uv run tools_check.py --as E017` - Should show only EXP-0033
- `uv run tools_check.py --as E012` - Should show EXP-0031 then EXP-0027
- `uv run tools_check.py --as E999` - Should show 0 claims

### Final Validation
- `uv run check.py` - All quality checks must pass

## What We Will NOT Do

- Add filtering by date range, status, or category
- Add pagination or limits
- Cache the CSV data in memory
- Add claim modification or deletion
- Change the MCP runtime or handler
- Add extra test files (the provided tests are sufficient)
- Use `print()` for debugging (use `logger` only)

## Implementation Order

1. Create the empty Pydantic input model
2. Add the tool function skeleton with decorator
3. Implement asker reading with error handling
4. Add CSV reading logic
5. Filter claims by employee_id
6. Sort by expense_date descending
7. Return as JSON
8. Add logging
9. Run tests and verify

## Estimated Changes

- Lines added: approximately 40-50 lines
- Lines modified: 0 (only additions)
- Files changed: 1 (`finnacle_mcp_server/server.py`)
