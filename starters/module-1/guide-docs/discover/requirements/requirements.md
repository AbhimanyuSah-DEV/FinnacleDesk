# Module 1 Requirements: The Gemini Call

## Goal
Implement `call_gemini()` in `gemini_client.py` to enable FinnacleDesk to communicate with Google's Gemini AI model, returning answers with accurate token counts for cost tracking.

## Functional Requirements

### FR1: Gemini API Integration
The `call_gemini(message_text, system_instruction)` function must:
- Create a Gemini client using the API key from `.env` 
- Call `client.models.generate_content()` with the specified model, message text, and system instruction
- Return the AI's response text

**Test:** `test_it_returns_the_answer` verifies the function returns Gemini's reply text.

### FR2: Real Token Count Reporting
The function must extract and return actual token counts from Gemini's response:
- Input tokens (prompt_token_count)
- Output tokens (candidates_token_count)  
- Total tokens (total_token_count)

These counts are used by LangSmith to calculate the actual cost of each call.

**Test:** `test_it_returns_the_real_token_counts` verifies token counts come from usage_metadata, not estimates.

### FR3: Automatic Retry with Backoff
When a call fails (e.g., 503 overload error):
- Retry up to 3 attempts total
- Wait longer between each attempt (exponential backoff: 1s, 2s, 4s)
- After 3 failures, raise `GeminiAPIError`

**Tests:** 
- `test_a_failure_is_retried` verifies a single failure is retried
- `test_it_gives_up_after_three_attempts` verifies exactly 3 attempts are made

### FR4: Duration Tracking
Return the total time taken for the call, including all retries.

**Test:** `test_it_reports_how_long_the_call_took` verifies duration is returned as a number.

### FR5: Correct Parameter Passing
Send the message text and system instruction to Gemini correctly:
- Use `contents=message_text`
- Use `config=types.GenerateContentConfig(system_instruction=system_instruction)`

**Test:** `test_it_sends_the_question_and_the_instruction` verifies parameters are sent correctly.

## Guardrails

### G1: API Key Security
**What must never happen:** The API key must never be printed to logs, written to files, or exposed in any way.

**How code enforces it:** 
- Key is read only from `.env` via `os.getenv("GEMINI_API_KEY")`
- No logging of the key value
- `.env` is in `.gitignore`

**Test:** Manual inspection during Finish stage with key check command.

### G2: Preserve Given Code
**What must never happen:** The given code (imports, `MODEL_NAME`, `GeminiAPIError`, `@traceable` decorator, locked test file) must not be modified.

**How code enforces it:** Only the body of `call_gemini()` and a helper function are added.

**Test:** File diff review shows only allowed changes.

### G3: LangSmith Tracing Compatibility
**What must never happen:** The `@traceable` decorator must remain functional to track costs in LangSmith.

**How code enforces it:** 
- `@traceable` line is preserved exactly
- Return dict includes `usage_metadata` with the structure LangSmith expects

**Test:** `check.py` verifies LangSmith integration works.

## Success Criteria
1. All tests in `test_module1.py` pass (6 passed, 1 skipped)
2. `ask.py` returns a reply with real token counts > 0
3. All checks in `check.py` pass (7/7)
