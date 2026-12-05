# Module 1 Execution Plan

## Files to Modify
1. **`gemini_client.py`** - Add implementation of `call_gemini()` function body

## Files NOT to Modify (Given/Locked)
- `handler.py` - Already handles GeminiAPIError correctly
- `main.py` - Server routes already configured
- `ask.py` - CLI tool already configured
- `check.py` - Validation script already configured
- `ui/` - Chat interface already built
- `tests/test_module1.py` - Locked test file
- `pyproject.toml` - Dependencies already specified

## Implementation Order

### Step 1: Implement the Gemini API call
- Create helper function `_call_gemini_with_retry()` with tenacity retry decorator
- Use `genai.Client(api_key=os.getenv("GEMINI_API_KEY"))`
- Call `client.models.generate_content()` with correct parameters
- Track duration with `time.time()`
- Extract token counts from `response.usage_metadata`

### Step 2: Implement the main function
- Keep the existing `@traceable` decorator
- Call the helper function in a try/except block
- Catch any exception after retries and raise `GeminiAPIError`

### Step 3: Test the implementation
- Run `uv run pytest tests/test_module1.py` to verify logic with fake client
- Run `uv run check.py` to verify integration
- Run `uv run ask.py` to verify live API works with real tokens

## What We Will NOT Do
- Modify any test files
- Change any given files
- Add logging of API keys
- Estimate or calculate token counts (only use real values from API)
- Create additional features beyond the basic call

## Testing Strategy
- Unit tests use a fake Gemini client (no API key needed)
- Integration tests use real API key from `.env`
- Verify token counts are real values, not estimates
- Verify retry logic with simulated failures
- Verify error handling after all retries exhausted
