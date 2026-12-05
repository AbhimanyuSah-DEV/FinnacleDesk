# Module 1 Requirements Verification Questions

## Question 1: Package Verification
Should we verify the `google-genai` package name on PyPI before implementing?
- A) Yes, verify on PyPI first
- B) No, trust the given pyproject.toml
- C) Use the older google-generativeai package
- D) Other (please describe)

**Recommended:** A
**Reason:** The workflow says "If you think a version is wrong, check PyPI rather than your memory."

[Answer]: A (verified - google-genai is correct)

## Question 2: Retry Strategy
Should retries happen on any exception, or only specific error types (like 503)?
- A) Retry on any exception
- B) Only retry on network/503 errors
- C) Only retry on specific Gemini errors
- D) Other (please describe)

**Recommended:** A
**Reason:** The spec says "If a call fails" without specifying error types, and robustness benefits from wider retry.

[Answer]: A (go with the assumption)

## Question 3: Duration Tracking
Should duration include retry wait times?
- A) Yes, track total time including all retries
- B) No, only track successful call time
- C) Track both separately
- D) Other (please describe)

**Recommended:** A
**Reason:** The function signature says "the seconds the call took, including any retries"

[Answer]: A (confirmed by docstring)

## Assumptions Made
1. The `@traceable` decorator will correctly receive the usage_metadata dict for LangSmith cost tracking
2. Empty responses from Gemini (no text) should return empty string "" not None
3. The tenacity retry decorator will work correctly with the @traceable decorator when stacked
4. API keys in .env are already properly formatted and valid
