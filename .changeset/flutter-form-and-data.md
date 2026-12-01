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
  through `onChangeEnd`, with marks and a value bubble.
- `Rating` takes whole or half points; screen readers adjust it like a slider.
- `ScrollArea` draws a thin overlay bar and can fade the edges that hide content.
- `Table` lays out header, body and footer rows in one grid that scrolls sideways when wide.
  Its parts share names with Flutter's `Table`, `TableRow` and `TableCell`, so import one of them
  with a prefix.
- `Accordion` and `Accordion.multiple` open sections with a height animation and keep their
  content's state while closed.
- `EmptyActions` no longer wraps its last action when its parent sizes it to its content
  (an `IntrinsicWidth` or a table column); its spacing is now counted in that width.
