import { hydrateRoot } from 'react-dom/client';
import { renderToString } from 'react-dom/server';
import { beforeEach, expect, onTestFinished, test, vi } from 'vitest';
import { cdp, page, userEvent } from 'vitest/browser';
import { render } from 'vitest-browser-react';

import { CodeBlock, IdsProvider } from '../src';
import { skipWithoutCdp } from './engines';
import { testTheme } from './theme';
import { isLazy, LAZY_NAMES } from '../src/components/data/code-block/lib/highlight';
import { LAZY_LANGUAGES } from '../src/components/data/code-block/lib/lazy-languages';

const SAVE = `export function Save() {
  return <Button>저장</Button>;
}`;

const LONG_LINE = `const query = new URLSearchParams({ page: '1', size: '20', sort: 'createdAt,desc', filter: 'status:open' });`;

const RUST = `fn main() {
    println!("hello");
}`;

async function acceptClipboardWritePrompt() {
  const session = cdp();
  const { targetInfo } = await session.send('Target.getTargetInfo');
  const { browserContextId } = targetInfo;
  await session.send('Browser.grantPermissions', {
    permissions: ['clipboardSanitizedWrite'],
    browserContextId,
  });
  return async () => {
    await session.send('Browser.resetPermissions', { browserContextId });
  };
}

async function pastedText() {
  const scratch = document.createElement('textarea');
  document.body.append(scratch);
  scratch.focus();
  await userEvent.paste();
  const text = scratch.value;
  scratch.remove();
  return text;
}

const tokensIn = (root: ParentNode, token: string) =>
  Array.from(root.querySelectorAll(`[data-token="${token}"]`), (element) => element.textContent);

const visibleLanguageIn = (root: ParentNode) =>
  root.querySelector<HTMLElement>('figure > [aria-hidden="true"], figure > div > button')!;

function withoutClipboard() {
  const clipboard = vi.spyOn(navigator, 'clipboard', 'get').mockReturnValue(undefined as never);
  onTestFinished(() => clipboard.mockRestore());
}

const copyingSucceeds = () => {
  const writeText = vi.fn(async (_text: string) => {});
  const clipboard = vi
    .spyOn(navigator, 'clipboard', 'get')
    .mockReturnValue({ writeText } as unknown as Clipboard);
  onTestFinished(() => clipboard.mockRestore());
  return writeText;
};

beforeEach(async () => {
  await page.viewport(1024, 768);
});

test('SSR: figure named by its caption, built-in languages highlighted, lines joined by newlines', () => {
  const doc = new DOMParser().parseFromString(
    renderToString(
      <CodeBlock language="tsx" highlight={[2]}>
        <CodeBlock.Title>save.tsx</CodeBlock.Title>
        <CodeBlock.LineNumbers />
        {`\n${SAVE}\n`}
      </CodeBlock>,
    ),
    'text/html',
  );

  const figure = doc.querySelector('figure')!;
  expect(figure.firstElementChild!.tagName).toBe('FIGCAPTION');
  expect(figure.querySelector('figcaption')!.textContent).toBe('save.tsxtsx');
  expect(figure.querySelector('figcaption button')).toBeNull();
  expect(figure).toHaveAttribute('data-line-numbers');
  expect(doc.querySelector('button')).toBeNull();
  expect(visibleLanguageIn(doc).textContent).toBe('tsx');
  expect(doc.querySelector('code')!.textContent).toBe(SAVE);
  expect(tokensIn(doc, 'keyword')).toEqual(
    expect.arrayContaining(['export', 'function', 'return']),
  );
  expect(
    Array.from(doc.querySelectorAll('[data-highlighted]'), (line) =>
      line.getAttribute('data-line'),
    ),
  ).toEqual(['2']);
});

test('the copy button writes the code, without line numbers, to the clipboard', async (context) => {
  skipWithoutCdp(context);
  const revokeClipboardWrite = await acceptClipboardWritePrompt();
  onTestFinished(revokeClipboardWrite);
  const screen = await render(
    <CodeBlock language="tsx">
      <CodeBlock.LineNumbers />
      {SAVE}
    </CodeBlock>,
  );

  await userEvent.click(screen.getByRole('button', { name: 'tsx 복사' }));
  await expect.element(screen.getByRole('status')).toHaveTextContent('복사했습니다');
  await expect
    .element(screen.getByRole('button', { name: '복사했습니다' }))
    .toHaveAttribute('data-copied');
  expect(await pastedText()).toBe(SAVE);
});

test('selecting the code and copying it leaves the line numbers out', async () => {
  const screen = await render(
    <CodeBlock language="tsx">
      <CodeBlock.LineNumbers />
      {SAVE}
    </CodeBlock>,
  );
  const code = screen.container.querySelector('code')!;

  const selection = getSelection()!;
  selection.selectAllChildren(code);
  await userEvent.copy();
  selection.removeAllRanges();

  expect(await pastedText()).toBe(SAVE);
});

test.for([
  { language: undefined, name: '복사' },
  { language: 'ts', name: 'ts 복사' },
])(
  'without a title, the first line of $language code ends before the copy button when scrolled to its end',
  async ({ language, name }) => {
    const screen = await render(
      <div className="w-72">
        <CodeBlock language={language}>{'x'.repeat(200)}</CodeBlock>
      </div>,
    );
    const pre = screen.container.querySelector('pre')!;
    pre.scrollLeft = pre.scrollWidth;
    await expect.poll(() => pre.scrollLeft).toBeGreaterThan(0);

    const firstLineText = document.createRange();
    firstLineText.selectNodeContents(screen.container.querySelector('[data-line="1"]')!);
    const firstRow = firstLineText.getClientRects()[0]!;
    const button = screen.getByRole('button', { name }).element();
    await userEvent.hover(button);

    expect(firstRow.right).toBeLessThanOrEqual(button.getBoundingClientRect().left);
  },
);

test('a long line scrolls sideways from the keyboard once Tab reaches the code', async () => {
  const screen = await render(
    <>
      <button type="button">앞</button>
      <div className="w-72">
        <CodeBlock language="ts">{LONG_LINE}</CodeBlock>
      </div>
    </>,
  );
  const pre = screen.container.querySelector('pre')!;
  await expect.element(pre).toHaveAttribute('tabindex', '0');

  await userEvent.click(screen.getByRole('button', { name: '앞' }));
  await userEvent.keyboard('{Tab}');
  await expect.element(screen.getByRole('button', { name: 'ts 복사' })).toHaveFocus();
  await userEvent.keyboard('{Tab}');
  expect(document.activeElement).toBe(pre);

  for (let step = 0; step < 5; step++) await userEvent.keyboard('{ArrowRight}');
  await expect.poll(() => pre.scrollLeft).toBeGreaterThan(0);
});

test('a lazily loaded language hydrates as plain text, then highlights', async () => {
  const errors = vi.spyOn(console, 'error');
  const tree = (
    <IdsProvider theme={testTheme}>
      <CodeBlock language="rust">{RUST}</CodeBlock>
    </IdsProvider>
  );
  const html = renderToString(tree);
  expect(html).not.toMatch(/data-token="/);

  const container = document.createElement('div');
  container.innerHTML = html;
  document.body.append(container);
  const root = hydrateRoot(container, tree, { onRecoverableError: (error) => errors(error) });

  await expect.poll(() => tokensIn(container, 'keyword')).toContain('fn');
  expect(container.querySelector('code')!.textContent).toBe(RUST);
  expect(errors).not.toHaveBeenCalled();

  root.unmount();
  container.remove();
  errors.mockRestore();
});

test('only the names in the lazy bundle ask for it', () => {
  const bundled = LAZY_LANGUAGES.flatMap((syntax) => [
    syntax.displayName,
    ...(syntax.aliases ?? []),
  ]);

  expect([...LAZY_NAMES].sort()).toEqual(bundled.sort());
  expect(isLazy('Rust')).toBe(true);
  expect(isLazy('brainfuck')).toBe(false);
  expect(isLazy('tsx')).toBe(false);
});

test('an unknown language stays plain and keeps its name', async () => {
  const screen = await render(<CodeBlock language="brainfuck">{'++[>+<-]'}</CodeBlock>);

  await expect.element(screen.getByRole('button', { name: 'brainfuck 복사' })).toBeVisible();
  expect(screen.container.querySelector('[data-token]')).toBeNull();
});

test('the copy button is named by the language it shows and the figure is not named by the button', async () => {
  const screen = await render(
    <CodeBlock language="tsx">
      <CodeBlock.Title>save.tsx</CodeBlock.Title>
      {SAVE}
    </CodeBlock>,
  );

  const button = screen.getByRole('button', { name: 'tsx 복사', exact: true });
  await expect.element(button).toHaveTextContent('tsx');
  await expect
    .element(screen.getByRole('figure', { name: 'save.tsx', exact: false }))
    .toBeVisible();
  expect(screen.container.querySelector('figcaption')!.textContent).not.toContain('복사');
});

test('a custom name keeps the visible language in front, and is left alone when it already holds it', async () => {
  const screen = await render(
    <>
      <CodeBlock language="bash">
        {'pnpm install'}
        <CodeBlock.Copy aria-label="명령어 복사" />
      </CodeBlock>
      <CodeBlock language="bash">
        {'pnpm install'}
        <CodeBlock.Copy aria-label="설치 bash 복사" />
      </CodeBlock>
      <CodeBlock>
        {'pnpm install'}
        <CodeBlock.Copy aria-label="로그 복사" />
      </CodeBlock>
    </>,
  );

  await expect
    .element(screen.getByRole('button', { name: 'bash 명령어 복사', exact: true }))
    .toBeVisible();
  await expect
    .element(screen.getByRole('button', { name: '설치 bash 복사', exact: true }))
    .toBeVisible();
  await expect
    .element(screen.getByRole('button', { name: '로그 복사', exact: true }))
    .toBeInTheDocument();
});

test('a custom icon replaces the one the copy button draws', async () => {
  const screen = await render(
    <CodeBlock language="bash">
      {'pnpm install'}
      <CodeBlock.Copy>
        <svg data-testid="scissors" aria-hidden="true" />
      </CodeBlock.Copy>
    </CodeBlock>,
  );

  const button = screen.getByRole('button', { name: 'bash 복사' });
  await expect.element(button.getByTestId('scissors')).toBeInTheDocument();
  expect(button.element().querySelectorAll('svg')).toHaveLength(1);
});

test('after copying, the visible text, the name and the announcement all say it was copied', async () => {
  const writeText = copyingSucceeds();
  const screen = await render(<CodeBlock language="tsx">{SAVE}</CodeBlock>);

  await userEvent.click(screen.getByRole('button', { name: 'tsx 복사' }));

  const copied = screen.getByRole('button', { name: '복사했습니다', exact: true });
  await expect.element(copied).toHaveTextContent('복사했습니다');
  await expect.element(screen.getByRole('status')).toHaveTextContent('복사했습니다');
  expect(writeText).toHaveBeenCalledWith(SAVE);
});

test('without the Clipboard API the language stays as text and there is no button', async () => {
  withoutClipboard();
  const screen = await render(<CodeBlock language="tsx">{SAVE}</CodeBlock>);

  expect(screen.container.querySelector('button')).toBeNull();
  expect(visibleLanguageIn(screen.container)).toBeVisible();
  expect(visibleLanguageIn(screen.container).textContent).toBe('tsx');
});

test('the copy button appears after hydration without moving the language or the code', async () => {
  const errors = vi.spyOn(console, 'error');
  onTestFinished(() => errors.mockRestore());
  const tree = (
    <IdsProvider theme={testTheme}>
      <CodeBlock language="tsx">{SAVE}</CodeBlock>
    </IdsProvider>
  );
  const container = document.createElement('div');
  container.innerHTML = renderToString(tree);
  document.body.append(container);
  onTestFinished(() => container.remove());

  const textBoxOf = (element: Element) => {
    const range = document.createRange();
    range.selectNodeContents(element);
    const { right, top, width } = range.getBoundingClientRect();
    return [right, top, width].map(Math.round);
  };
  const languageBox = () =>
    textBoxOf(visibleLanguageIn(container).querySelector('span:last-child')!);
  const codeBox = () => textBoxOf(container.querySelector('code')!);
  const before = { language: languageBox(), code: codeBox() };

  const root = hydrateRoot(container, tree, { onRecoverableError: (error) => errors(error) });
  onTestFinished(() => root.unmount());
  await expect.poll(() => container.querySelector('button')).not.toBeNull();

  expect({ language: languageBox(), code: codeBox() }).toEqual(before);
  expect(errors).not.toHaveBeenCalled();
});

test.for([
  { code: '- a\n+ b', signs: ['- ', '+ '] },
  { code: '-a\n+b\n c', signs: ['-', '+', ' '] },
  { code: '@@ -1 +1 @@\n-a\n+b', signs: ['', '-', '+'] },
])(
  'a diff puts each sign of $code in a two-character column and keeps the text',
  async ({ code, signs }) => {
    const screen = await render(<CodeBlock language="diff">{code}</CodeBlock>);
    const lines = [...screen.container.querySelectorAll('[data-line]')];
    const columns = lines.map((line) => line.firstElementChild!);

    expect(screen.container.querySelector('code')!.textContent).toBe(code);
    expect(columns.map((column) => column.textContent)).toEqual(signs);
    expect(new Set(columns.map((column) => column.getBoundingClientRect().width)).size).toBe(1);
  },
);

test.each(['light', 'dark'] as const)(
  'the copy button fades a long line into the plate it sits on in %s mode',
  async (mode) => {
    const screen = await render(
      <IdsProvider theme={testTheme} mode={mode}>
        <CodeBlock language="ts">{LONG_LINE}</CodeBlock>
      </IdsProvider>,
    );
    const plate = getComputedStyle(screen.container.querySelector('figure')!).backgroundColor;
    const frame = screen.container.querySelector('figure > div:has(button)')!;

    expect(getComputedStyle(frame).backgroundImage).toContain(plate);
    expect(plate).not.toBe('rgba(0, 0, 0, 0)');
  },
);

test('a title that is a path splits into its directory and its file, and any other title does not', async () => {
  const screen = await render(
    <>
      <CodeBlock language="ts">
        <CodeBlock.Title>src/utils/query.ts</CodeBlock.Title>
        {SAVE}
      </CodeBlock>
      <CodeBlock language="html">
        <CodeBlock.Title>{'홈페이지의 </body> 앞에'}</CodeBlock.Title>
        {SAVE}
      </CodeBlock>
    </>,
  );

  await expect.element(screen.getByText('src/utils/', { exact: true })).toBeVisible();
  await expect.element(screen.getByText('query.ts', { exact: true })).toBeVisible();
  await expect.element(screen.getByText('홈페이지의 </body> 앞에', { exact: true })).toBeVisible();
});

test('the code is drawn on a soft plate unless the app picks another variant', async () => {
  const screen = await render(<CodeBlock language="ts">{SAVE}</CodeBlock>);

  expect(screen.container.querySelector('figure')).toHaveAttribute('data-variant', 'soft');
});
