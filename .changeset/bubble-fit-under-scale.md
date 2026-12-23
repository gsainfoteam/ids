---
"@gsainfoteam/ids-react": patch
---

Bubble measures its longest line in layout pixels. Inside a popup that was still scaling open, it measured the scaled size, fitted too narrow a box and wrapped one more line than it had.
