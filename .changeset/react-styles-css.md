---
"@gsainfoteam/ids-react": minor
---

Ship `@gsainfoteam/ids-react/styles.css`. It holds the `@source` line that makes Tailwind scan the package, so the CSS entry imports it instead of writing a relative path into `node_modules`:

```css
@import 'tailwindcss';
@import '@gsainfoteam/ids-css';
@import '@gsainfoteam/ids-react/styles.css';
```

A stylesheet that still writes `@source '../node_modules/@gsainfoteam/ids-react/dist'` keeps working.
