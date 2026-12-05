# Module 1 Code Generation Plan

## Implementation Steps

### Step 1: Create the retry helper function
- [x] Add `_call_gemini_with_retry(message_text, system_instruction)` function
- [x] Apply `@retry` decorator with `stop_after_attempt(3)` and `wait_exponential(multiplier=1, min=1, max=4)`
- [x] Initialize `start_time = time.time()` to track duration

### Step 2: Implement the Gemini API call
- [x] Create `genai.Client(api_key=os.getenv("GEMINI_API_KEY"))`
- [x] Call `client.models.generate_content()` with:
  - `model=MODEL_NAME`
  - `contents=message_text`
  - `config=types.GenerateContentConfig(system_instruction=system_instruction)`

### Step 3: Extract response data
- [x] Calculate `duration = time.time() - start_time`
- [x] Access `response.usage_metadata` to get token counts
- [x] Extract `prompt_token_count`, `candidates_token_count`, `total_token_count`
- [x] Get reply text from `response.text` (use `or ""` for empty responses)

### Step 4: Return the result dict
- [x] Return dict with three keys:
  - `reply`: The response text
  - `usage_metadata`: Dict with `input_tokens`, `output_tokens`, `total_tokens`
  - `duration`: Time in seconds

### Step 5: Implement the main function
- [x] Keep existing `@traceable` decorator line unchanged
- [x] Add try/except block to call `_call_gemini_with_retry()`
- [x] Catch any exception and raise `GeminiAPIError` with descriptive message
- [x] Keep the docstring unchanged

## Code Structure

```python
@retry(stop=stop_after_attempt(3), wait=wait_exponential(multiplier=1, min=1, max=4))
def _call_gemini_with_retry(message_text: str, system_instruction: str) -> dict:
    # Track time, call API, extract tokens, return dict
    
@traceable(...)  # Keep this line exactly as given
def call_gemini(message_text: str, system_instruction: str) -> dict:
    # Try the retry function, catch and convert exceptions
```

## Verification After Each Step
- After Step 4: Run unit tests to verify fake client integration
- After Step 5: Run all tests and checks with real API key
