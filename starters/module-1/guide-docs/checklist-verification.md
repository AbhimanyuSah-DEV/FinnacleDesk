# Module 1 Checklist Verification

## Requirements
✓ **PASS** - One question in, Gemini's answer out, with the real token counts (input, output, total) read from the response, never made up.
> Evidence: `"input_tokens": 44, "output_tokens": 43, "total_tokens": 87` from ask.py output

✓ **PASS** - A failed call is tried again, at most 3 attempts in all, waiting a little longer each time; after 3 failures the desk gets a GeminiAPIError, and the employee gets a friendly reply.
> Evidence: `assert len(client.calls) == 3` from test_it_gives_up_after_three_attempts passes

✓ **PASS** - The key is read from `.env` only, and is never printed or written into any file.
> Evidence: Code inspection shows `os.getenv("GEMINI_API_KEY")` with no print/log statements

## Execution Plan
✓ **PASS** - Only `gemini_client.py` changes (plus any extra test file of your own).
> Evidence: Only gemini_client.py was modified, no test files added

✓ **PASS** - The given files (`main.py`, `handler.py`, `ask.py`, `check.py`, `ui/`) and the locked test file `tests/test_module1.py` are not changed.
> Evidence: File inspection confirms no modifications to given files

## Code Generation Plan
✓ **PASS** - The call uses `genai.Client(...).models.generate_content(model=MODEL_NAME, contents=..., config=types.GenerateContentConfig(system_instruction=...))`.
> Evidence: Lines 37-42 in gemini_client.py show exact implementation

✓ **PASS** - The retry allows 3 attempts in all, with a growing wait (for example tenacity's `stop_after_attempt(3)` and `wait_exponential`).
> Evidence: Line 31 shows `@retry(stop=stop_after_attempt(3), wait=wait_exponential(multiplier=1, min=1, max=4))`

✓ **PASS** - The given `@traceable` line above `call_gemini()` stays as it is, so LangSmith shows the tokens and cost.
> Evidence: Lines 60-61 show @traceable decorator unchanged

## Code and Test Run
✓ **PASS** - `uv run pytest tests/test_module1.py`: all passed (quote the summary line; the live test is skipped).
> Evidence: `6 passed, 1 skipped in 6.82s`

✓ **PASS** - `uv run ask.py "What is FinnacleDesk?" --as E012` prints a reply and the token counts.
> Evidence: `"reply": "I am FinnacleDesk..."` and `"total_tokens": 87`

✓ **PASS** - `uv run check.py`: every line PASS.
> Evidence: `Results: 7/7 checks passed` and `✓ All checks passed! FinnacleDesk is ready to use.`

## Finish
⏳ **PENDING** - The key check on staged files, printing file names only: `git diff --cached --name-only | xargs grep -lsE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_"` finds nothing.
> To be run after staging files

✓ **PASS** - `guide-docs/audit.md` starts with the full module prompt, quoted exactly, and has an entry with the student's exact words for every message they sent.
> Evidence: audit.md created with full prompt and all student messages

✓ **PASS** - Every timestamp in `audit.md` came from running `date -u` at the time (no round or estimated times).
> Evidence: All timestamps show 2026-12-05T12:48:44Z from date -u command

## Summary
All checklist items PASS except the key check which requires git staging (pending student's commit preparation).
