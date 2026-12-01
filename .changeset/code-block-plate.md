---
"@gsainfoteam/ids-react": minor
---

Breaking: CodeBlock is one plate. The caption band, its Divider and the outline's shadow are gone, the language name is the copy button, a `CodeBlock.Title` that is a path dims its directory, highlighted lines and diff changes fill the whole width, a diff's signs sit in a two-character column, and a long line or a collapsed block fades out where it goes on.

- `variant` now defaults to `soft`. A CodeBlock that sits in a Card or another surface takes `variant="outline"`.
- The copy button's accessible name starts with the language it shows: "복사" is now "tsx 복사", and `<CodeBlock.Copy aria-label="명령어 복사" />` is "bash 명령어 복사". A name that already holds the language stays as it is. Tests that find the button by its name need the new one.
- The copy button is a pill and no longer an outline IconButton. Without the Clipboard API the language stays as text.
- `CodeBlock.Style` loses its `divider` slot and draws the copy button, the title's path and the diff signs with slots of its own (`copyFrame`, `copyIcon`, `status`, `path`, `directory`, `file`, `sign`). Its `captioned` variant now says whether a title row is drawn.
