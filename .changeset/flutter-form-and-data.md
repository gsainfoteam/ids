---
"ids_flutter": minor
---

Add `Progress`, `Radio` and `RadioGroup`, `Slider`, `Rating`, `ScrollArea`, `Table` and
`Accordion`. Their API, states and values follow the React components; the form controls take
their sizes and colors from the Figma file.

- `Progress` reads its value as a sentence (`65%`, or what `getValueLabel` returns), slides
  without a value, and fills from the start edge in right-to-left text.
- `Radio` only lives in a `RadioGroup`, which uses Flutter's `RadioGroup` for arrow keys and
  focus order and adds Home and End. A `label` makes the whole row pressable and names the radio.
- `Slider` and `Slider.range` report while dragging through `onChanged` and once at the end
  through `onChangeEnd`, with marks, a value bubble you can replace through
  `valueLabelBuilder`, and `minStepsBetweenThumbs` on a range.
- `Rating` takes whole or half points; screen readers adjust it like a slider, and
  `itemBuilder` receives each item's state to draw its own glyph.
- `ScrollArea` draws its own overlay bars. `ScrollAreaScrollbar`, `ScrollAreaCorner` and
  `ScrollAreaViewport` go in `children`, and a bar declared before the content sits on the start
  or top side. `ScrollAreaViewport` uses the app's own scroll view, such as a `ListView`, as it
  is. `fade` takes the axes to fade (`x`, `y`, `both`). Long content with nothing to focus
  becomes a Tab stop that the arrow keys, PageUp, PageDown, Home and End scroll. On touch, the
  thumb is grabbed by holding it for a moment, so quick swipes along the edge scroll the content.
- `Table` lays out header, body and footer rows in its own grid: `colSpan` and `rowSpan` on
  cells, `columnWidths`, `current` rows, and a header that stays on top when the table scrolls
  inside a bounded height. It wraps body cell text before it scrolls sideways, while header labels stay on one line, and Tab follows the rows in order. Its parts share names
  with Flutter's `Table`, `TableRow` and `TableCell`, so import one of them with a prefix.
- `Accordion` and `Accordion.multiple` open sections with a height animation and keep their
  content's state while closed. On the web a trigger reads as a button inside a heading, as
  React's `<h3><button>` does.
