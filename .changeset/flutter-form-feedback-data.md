---
"ids_flutter": minor
---

Add `Switch`, `TextArea` (with `TextAreaCount`), `PasswordField`, `NumberField` (with `NumberFieldStepper`, `NumberFieldIncrement` and `NumberFieldDecrement`), `Alert`, `Chip`, `Pagination` and `Marquee` (with `MarqueeItem` and `MarqueePause`). Their API, states and values follow the React components, and `ids.dart` re-exports `NumberFormat` for `NumberField.format`. `Button` takes `selected` for the current page. `TextArea.resize` draws a drag handle for `vertical`, `horizontal` and `both`, and `NumberField` does its step math with the `decimal` package.
