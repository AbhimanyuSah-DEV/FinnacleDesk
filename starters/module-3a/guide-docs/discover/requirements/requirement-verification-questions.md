# Requirement Verification Questions for Module 3a

## Question 1: Which fields should each claim include?

The expense_claims.csv file has these columns: claim_id, employee_id, expense_date, vendor, category, amount, status, decided_by, submitted_on.

**A.** Return only essential fields: claim_id, expense_date, amount, status  
**B.** Return all columns from the CSV file  
**C.** Return all columns except decided_by (internal field)  
**D.** Other (please describe)

**Recommended: B** - The tests check that all fields are present, and the AI model needs complete information to answer questions about claims.

[Answer]: B - Every column in data/expense_claims.csv. 

---

## Question 2: How should dates be formatted in the response?

**A.** Keep the YYYY-MM-DD format from the CSV file  
**B.** Convert to a more readable format like "7 Dec 2026"  
**C.** Return as Unix timestamps  
**D.** Other (please describe)

**Recommended: A** - The CSV already uses ISO date format (YYYY-MM-DD), which is standard and machine-readable.

[Answer]: A - YYYY-MM-DD, as in the file. 

---

## Question 3: What does "newest first" mean - which date field determines the order?

**A.** Sort by expense_date (when the expense occurred) - newest first  
**B.** Sort by submitted_on (when the claim was submitted) - newest first  
**C.** Don't sort, return in CSV file order  
**D.** Other (please describe)

**Recommended: A** - The expense_date is what employees think of as "my last claim" (when they spent the money).

[Answer]: A - The expense date, so 'my last claim' is the first one. 

---

## Question 4: How should pending claims with empty "decided_by" be handled?

Looking at the data, EXP-0033 has status "pending" and an empty decided_by field.

**A.** Return decided_by as an empty string ""  
**B.** Return decided_by as null  
**C.** Omit the decided_by field for pending claims  
**D.** Other (please describe)

**Recommended: A** - Keep the field present with an empty value so the response structure is consistent.

[Answer]: A - Keep it as an empty value. The tests check that every field is there. 

---

## Question 5: What error message should appear when there's no asker_id in the request metadata?

**A.** "Authentication required: unable to determine who is asking"  
**B.** "No asker_id in request metadata"  
**C.** "Missing asker information in request"  
**D.** Other (please describe)

**Recommended: B** - Clear and specific, mentions "asker" which the test checks for.

[Answer]: B - No asker_id in request metadata (must include the word "asker" for the test). 

---

## Question 6: Should the tool read the CSV file on every call or cache it in memory?

**A.** Read the CSV file fresh on every call  
**B.** Load and cache the data in memory when the server starts  
**C.** Cache with a time-based refresh (e.g., every 5 minutes)  
**D.** Other (please describe)

**Recommended: A** - The file is small (6 claims), and reading it fresh ensures the data is always current.

[Answer]: A - Read it on every call. The file is small, and the answer is always current. 

---

## Assumptions

1. **Tool takes zero inputs**: The tool has no parameters (except ctx which FastMCP provides). The AI model cannot specify employee_id, date ranges, or any filters.

2. **Asker comes from system metadata**: The asker_id is read from `ctx.request_context.meta.asker_id` using `getattr()`, never from tool arguments.

3. **Empty result for unknown employees**: If an employee_id doesn't exist in the CSV or has no claims, return an empty JSON array `[]`.

4. **Amount format**: Return amounts as integers (whole rupees) exactly as they appear in the CSV, with no currency symbol.

5. **All claims returned**: No pagination or filtering - return all of the asker's claims (the dataset is small enough).

6. **Standard error for logging**: Use `logger.info()` or `logger.error()` which write to stderr, never `print()` which would break the MCP protocol.
