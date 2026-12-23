---
'@gsainfoteam/ids-react': minor
---

Add InlineField, text that turns into an input in the same place when pressed, for renaming. Enter or leaving the field saves, Escape restores, and `onValueChange` is called once per save. It inherits the type of the element around it, starts from a menu through `editing` / `onEditingChange`, checks native constraints such as `required` before saving, and submits its saved value by `name`.
