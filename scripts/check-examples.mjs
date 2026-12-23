import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const examples = fileURLToPath(new URL('../examples/', import.meta.url));

const serverRenderedIds = [
  ['IdsProvider theme', '--ids-theme-light-bg-primary-solid:#155dfc'],
  ['glossy Button', 'data-variant="glossy"'],
  ['Dialog.Trigger', 'aria-haspopup="dialog"'],
  ['Select', 'data-select=""'],
  ['Select placeholder', '과일을 고르세요'],
  ['TextField in Field', 'data-text-field=""'],
  ['DateField in Field', 'data-date-field=""'],
  ['Menu.Trigger', 'aria-haspopup="menu"'],
];

const utilityOnlyIdsUses = '.bg-control-outline';

const idsFonts = ['Pretendard GOV Variable', 'Geist Mono Variable'];

const fontFaceOf = (css, family) =>
  [...css.matchAll(/@font-face\s*\{[^}]*\}/g)].find(
    ([rule]) => rule.includes(family) && rule.includes('.woff2'),
  );

const apps = [
  {
    name: 'next-app-router',
    html: () => readFileSync(join(examples, 'next-app-router/.next/server/app/index.html'), 'utf8'),
    stylesheet: (href) => join(examples, 'next-app-router/.next', href.replace(/^\/_next\//, '')),
    extra: [['Link asChild around next/link from a Server Component', 'data-link=""']],
  },
  {
    name: 'tanstack-start',
    html: async () => {
      const entry = pathToFileURL(join(examples, 'tanstack-start/dist/server/server.js')).href;
      const { default: server } = await import(entry);
      const response = await server.fetch(new Request('http://localhost/'));
      if (!response.ok) throw new Error(`GET / answered ${response.status}`);
      return response.text();
    },
    stylesheet: (href) => join(examples, 'tanstack-start/dist/client', href),
    extra: [['Link made a router link by createLink', 'data-link=""']],
  },
  {
    name: 'astro',
    html: () => readFileSync(join(examples, 'astro/dist/index.html'), 'utf8'),
    stylesheet: (href) => join(examples, 'astro/dist', href),
    extra: [
      ['React island', '<astro-island'],
      ['static React outside the island', '정적 버튼'],
    ],
  },
];

const failures = [];

for (const app of apps) {
  let html;
  try {
    html = await app.html();
  } catch (error) {
    failures.push(`${app.name}: no server-rendered HTML (${error.message}). Build it first.`);
    continue;
  }

  for (const [what, marker] of [...serverRenderedIds, ...(app.extra ?? [])])
    if (!html.includes(marker)) failures.push(`${app.name}: ${what} is missing (${marker})`);

  const hrefs = [...html.matchAll(/<link[^>]+rel="stylesheet"[^>]*href="([^"]+\.css)"/g)].map(
    (match) => match[1],
  );
  const css = hrefs
    .map(app.stylesheet)
    .filter((file) => existsSync(file))
    .map((file) => readFileSync(file, 'utf8'))
    .join('\n');
  if (!css.includes(utilityOnlyIdsUses))
    failures.push(
      `${app.name}: the stylesheet has no ${utilityOnlyIdsUses}, so @gsainfoteam/ids-react/styles.css did not make Tailwind scan the package`,
    );

  for (const family of idsFonts)
    if (!fontFaceOf(css, family))
      failures.push(
        `${app.name}: the stylesheet has no @font-face for ${family}, so the fonts in @gsainfoteam/ids-css did not reach the bundle`,
      );

  if (!failures.some((failure) => failure.startsWith(`${app.name}:`)))
    console.log(`ok ${app.name}`);
}

if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}
