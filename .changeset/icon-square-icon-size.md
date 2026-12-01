---
"@gsainfoteam/ids-react": minor
---

`IconButton` and `IconToggle` now follow a size class on their icon, the way `Button` does: `<IconButton icon={<PlusIcon className="size-5" />} />` draws a 20px icon and the square stays 36px. An icon with no size class keeps its 16px (14px in `tiny`). A size class that had no effect before now applies, and `Spinner size="tiny"` in an `icon` keeps the size it was given.
