# Requirements: Module 3a - The Claims Tool

## Goal

Add a secure tool `get_my_expense_claims` to the FinnacleDesk MCP server that allows employees to view their own expense claims. The tool enforces data privacy: an employee can only see their own claims, never another employee's data.

## Functional Requirements

### FR1: Return Employee's Own Claims
The tool returns all expense claims for the employee who is asking, as a JSON array. Each claim includes all fields from `data/expense_claims.csv`: claim_id, employee_id, expense_date, vendor, category, amount, status, decided_by, and submitted_on.

**Test:** `test_an_employee_sees_only_their_own_claims` verifies that E017 sees only claim EXP-0033.

### FR2: Sort Newest First by Expense Date
Claims are sorted by expense_date in descending order (newest first), so "my last claim" appears first in the list.

**Test:** `test_claims_come_newest_first` verifies that E012's claims appear as EXP-0031 (2026-12-02) before EXP-0027 (2026-11-20).

### FR3: Preserve Data Format
- Dates remain in YYYY-MM-DD format (ISO 8601)
- Amounts are whole numbers in rupees with no currency symbol
- Empty fields (like decided_by for pending claims) are returned as empty strings

**Test:** `test_each_claim_has_the_described_fields` checks that all 8 fields are present and dates are in YYYY-MM-DD format.

### FR4: Handle Unknown Employees
If the employee has no claims or doesn't exist in the data, return an empty JSON array `[]`.

**Test:** `test_an_unknown_employee_gets_no_claims` verifies that E999 receives an empty list.

## Security Guardrails

### SG1: Zero Tool Inputs
The tool accepts no parameters from the AI model. The only parameter is `ctx: Context` which FastMCP provides automatically. This prevents the AI model from being manipulated into requesting another employee's data.

**How enforced:** A Pydantic model with no fields validates the (empty) input schema.

**Test:** `test_the_tool_takes_no_inputs` verifies the tool's input schema has no properties.

### SG2: Asker Identity from System Only
The employee ID comes from `ctx.request_context.meta.asker_id`, which is set by the desk's `mcp_runtime.py`. The AI model never sees or controls this value. The meta object is read with `getattr(ctx.request_context.meta, "asker_id", None)` because it's an object, not a dictionary.

**How enforced:** The tool reads the asker from system metadata, not from any parameter the model could influence.

**Test:** `test_an_employee_sees_only_their_own_claims` and `test_claims_come_newest_first` verify isolation.

### SG3: Fail Secure When Asker Unknown
If `asker_id` is missing from the request metadata, the tool raises an error containing the word "asker" (e.g., "No asker_id in request metadata"). This prevents the tool from running without proper authentication context.

**How enforced:** Check if `asker_id` is None; if so, raise a RuntimeError with a message mentioning "asker".

**Test:** `test_a_call_with_no_asker_is_refused` verifies that calls without asker_id fail with an error message containing "asker".

## Non-Functional Requirements

### NFR1: MCP Protocol Compliance
The tool uses only `logger` for logging (writes to stderr), never `print()`, because the MCP server communicates over stdout.

### NFR2: Clear AI Model Description
The tool's docstring describes what it returns, each field's format, and that it takes no input. This helps the AI model (in Module 3b) understand when to use the tool.

### NFR3: Fresh Data
The CSV file is read on every tool call to ensure claims are always current. The file is small (6 claims), so there's no performance concern.

## Out of Scope

- Filtering by date range, status, or category (all claims returned)
- Pagination (small dataset doesn't require it)
- Claims validation or modification (read-only tool)
- Changes to `mcp_runtime.py`, `handler.py`, or test files
