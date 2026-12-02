---
"@gsainfoteam/ids-react": minor
---

Add `CodeBlock.Prompt`, which sets a command apart from its output. The text it wraps is a command with a `symbol` (`$` by default) in front, and the text left outside is that command's output. The symbol is drawn in CSS, so it is never selected, copied or read, and the copy button copies the commands alone.
