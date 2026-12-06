"""Module 3b: the guard. It runs before the agent, so a refused message never reaches the AI model."""

import re


# Off-topic keywords that indicate questions outside FinnacleDesk's scope
OFF_TOPIC_KEYWORDS = [
    # Weather and nature
    'weather', 'temperature', 'rain', 'snow', 'storm', 'forecast', 'climate',
    # Sports
    'sports', 'football', 'cricket', 'basketball', 'soccer', 'match', 'game', 'player', 'team', 'score',
    # News and current events
    'news', 'election', 'politics', 'president', 'minister', 'government', 'vote',
    # Entertainment
    'movie', 'film', 'actor', 'actress', 'music', 'song', 'singer', 'concert', 'album',
    # Technology (general)
    'phone', 'smartphone', 'iphone', 'android', 'app', 'download', 'install',
    # Travel (non-work)
    'vacation', 'holiday', 'tourist', 'beach', 'hotel', 'resort',
    # Food (non-work meals)
    'recipe', 'restaurant recommendation', 'cooking', 'chef',
    # Health (personal)
    'doctor', 'hospital', 'medicine', 'treatment', 'disease', 'symptoms',
    # General knowledge
    'capital', 'country', 'population', 'history', 'geography',
]


def refusal_for(text: str, asker_id: str) -> dict | None:
    """Refuse a message that names another employee's staff ID or is clearly off-topic.

    Staff IDs look like E012; people may type them in lower case too (e012).
    Off-topic questions are detected using keyword matching (imperfect but fast).
    
    Return None if the message may go on: it names no staff ID (or only the asker's own)
    and doesn't contain obvious off-topic keywords.
    Otherwise return {"title": "...", "reason": "..."}, in plain words for the employee.
    """
    text_lower = text.lower()
    
    # Check 1: Off-topic keywords
    for keyword in OFF_TOPIC_KEYWORDS:
        if keyword in text_lower:
            return {
                "title": "Outside my scope",
                "reason": "I only handle FinWorks Finance policy questions and expense claims. This question appears to be outside my scope."
            }
    
    # Check 2: Staff ID guard
    # Pattern: the letter E followed by 3 or 4 digits, as a whole word
    pattern = r'\bE\d{3,4}\b'
    
    # Find all staff IDs in the message (case insensitive)
    found_ids = re.findall(pattern, text, re.IGNORECASE)
    
    # Convert to uppercase for comparison
    found_ids_upper = [id.upper() for id in found_ids]
    asker_id_upper = asker_id.upper()
    
    # Check if any found ID is not the asker's own
    for found_id in found_ids_upper:
        if found_id != asker_id_upper:
            return {
                "title": "Only your own claims",
                "reason": "You can only see your own expense claims. Other employees' claims are private."
            }
    
    # No refusal needed
    return None
