import { expect, waitFor } from 'storybook/test';

import { Showcase } from '~story-kit';

import { Card } from '../card';

import { CodeBlock } from '.';

import type { Meta, StoryObj } from '@storybook/react-vite';

const variants = ['soft', 'outline'] as const;

const BUTTON = `import { Button } from '@gsainfoteam/ids-react';

export function Save({ pending }: { pending: boolean }) {
  // 저장 중에는 누르지 못하게 한다
  return (
    <Button variant="solid" disabled={pending}>
      저장
    </Button>
  );
}`;

const INSTALL = 'pnpm add @gsainfoteam/ids-react @gsainfoteam/ids-css';

const INSTALL_OUTPUT = `Packages: +42
Done in 3.1s`;

const LONG_LINE = `const query = new URLSearchParams({ page: '1', size: '20', sort: 'createdAt,desc', filter: 'status:open,owner:me' });`;

const SAMPLES = {
  bash: `# 의존성을 설치하고 개발 서버를 연다
pnpm install
pnpm --filter @gsainfoteam/ids-react storybook`,
  python: `def fibonacci(n: int) -> list[int]:
    numbers = [0, 1]
    while len(numbers) < n:
        numbers.append(numbers[-1] + numbers[-2])
    return numbers[:n]`,
  json: `{
  "name": "ids",
  "private": true,
  "packageManager": "pnpm@10.11.0"
}`,
  css: `.card {
  padding: 16px;
  border-radius: var(--ids-radius-container);
}`,
  diff: `  <Card.Footer>
-   <Button variant="ghost">취소</Button>
+   <Button variant="outline">취소</Button>
  </Card.Footer>`,
} as const;

const RUST = `fn main() {
    let names = vec!["Alice", "Bob"];
    for name in &names {
        println!("Hello, {name}!");
    }
}`;

const FORM = `import { Button, Field, TextField } from '@gsainfoteam/ids-react';
import { useState } from 'react';

export function ProfileForm({ onSave }: { onSave: (name: string) => Promise<void> }) {
  const [name, setName] = useState('');
  const [pending, setPending] = useState(false);

  const submit = async () => {
    setPending(true);
    try {
      await onSave(name);
    } finally {
      setPending(false);
    }
  };

  return (
    <form onSubmit={(event) => (event.preventDefault(), submit())}>
      <Field label="이름">
        <TextField value={name} onValueChange={setName} />
      </Field>
      <Button type="submit" disabled={pending}>
        저장
      </Button>
    </form>
  );
}`;

const codeOf = (canvasElement: HTMLElement) => canvasElement.querySelector('code')!;

const meta = {
  title: 'Data/CodeBlock',
  component: CodeBlock,
  tags: ['autodocs'],
  argTypes: {
    variant: { control: 'radio', options: variants },
    language: { control: 'text' },
    highlight: { control: 'object' },
    collapsedLines: { control: 'number' },
  },
  args: {
    language: 'tsx',
    variant: 'soft',
  },
  decorators: [
    (Story) => (
      <div className="w-full max-w-2xl">
        <Story />
      </div>
    ),
  ],
} satisfies Meta<typeof CodeBlock>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Playground: Story = {
  render: (args) => (
    <CodeBlock {...args}>
      <CodeBlock.Title>save.tsx</CodeBlock.Title>
      {BUTTON}
    </CodeBlock>
  ),
};

export const Usage: Story = {
  render: () => (
    <CodeBlock language="bash">
      <CodeBlock.Title>설치</CodeBlock.Title>
      {'pnpm add @gsainfoteam/ids-react @gsainfoteam/ids-css'}
    </CodeBlock>
  ),
  play: async ({ canvasElement }) => {
    await expect(canvasElement.querySelector('figcaption')).toHaveTextContent('설치bash');
    await expect(canvasElement.querySelector('figcaption button')).toBeNull();
    await expect(codeOf(canvasElement).textContent).toBe(INSTALL);
  },
};

export const Gallery: Story = {
  render: () => (
    <Showcase>
      <Showcase.Section
        title="Variant"
        description="soft 는 회색 판 하나입니다. outline 은 바탕 없이 테두리만 그려 Card 나 Editor 안에 씁니다."
      >
        {variants.map((variant) => (
          <Showcase.Row key={variant} label={variant}>
            <CodeBlock variant={variant} language="tsx">
              <CodeBlock.Title>save.tsx</CodeBlock.Title>
              {BUTTON}
            </CodeBlock>
          </Showcase.Row>
        ))}
      </Showcase.Section>

      <Showcase.Section
        title="Line numbers × Highlight"
        description="줄 번호는 CSS counter 라 글자가 아닙니다. 강조한 줄은 바탕과 왼쪽 막대로 보입니다."
      >
        {variants.map((variant) => (
          <Showcase.Row key={variant} label={variant}>
            <CodeBlock variant={variant} language="tsx" highlight={[4, 6]}>
              <CodeBlock.Title>save.tsx</CodeBlock.Title>
              <CodeBlock.LineNumbers />
              {BUTTON}
            </CodeBlock>
          </Showcase.Row>
        ))}
      </Showcase.Section>

      <Showcase.Section
        title="Title × Language"
        description="Title 은 판의 첫 줄이고 경로는 파일 이름만 진합니다. 언어 이름은 복사 버튼이고, 언어가 없으면 가리킬 때 아이콘만 나옵니다."
      >
        <Showcase.Row label="Title + language">
          <CodeBlock language="bash">
            <CodeBlock.Title>터미널</CodeBlock.Title>
            {INSTALL}
          </CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="path">
          <CodeBlock language="tsx">
            <CodeBlock.Title>src/components/form/save.tsx</CodeBlock.Title>
            {BUTTON}
          </CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="language">
          <CodeBlock language="bash">{INSTALL}</CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="none">
          <CodeBlock>{INSTALL}</CodeBlock>
        </Showcase.Row>
      </Showcase.Section>

      <Showcase.Section
        title="Overflow"
        description="긴 줄은 가로로 스크롤하고, 넘친 쪽 끝이 흐려집니다."
      >
        <Showcase.Row label="Title">
          <CodeBlock language="ts">
            <CodeBlock.Title>scroll</CodeBlock.Title>
            <CodeBlock.LineNumbers />
            {LONG_LINE}
          </CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="language">
          <CodeBlock language="ts">{LONG_LINE}</CodeBlock>
        </Showcase.Row>
      </Showcase.Section>

      <Showcase.Section
        title="Diff"
        description="바뀐 줄은 폭 전체에 바탕이 깔리고 부호는 왼쪽 2ch 칸에 섭니다."
      >
        {variants.map((variant) => (
          <Showcase.Row key={variant} label={variant}>
            <CodeBlock variant={variant} language="diff">
              <CodeBlock.Title>save.tsx</CodeBlock.Title>
              <CodeBlock.LineNumbers />
              {SAMPLES.diff}
            </CodeBlock>
          </Showcase.Row>
        ))}
      </Showcase.Section>

      <Showcase.Section
        title="Prompt"
        description="CodeBlock.Prompt 로 감싼 글은 명령이고, 감싸지 않은 글은 흐린 출력입니다. 기호는 글자가 아니라 복사되지 않습니다."
      >
        {variants.map((variant) => (
          <Showcase.Row key={variant} label={variant}>
            <CodeBlock variant={variant} language="bash">
              <CodeBlock.Prompt>{INSTALL}</CodeBlock.Prompt>
              {INSTALL_OUTPUT}
              <CodeBlock.Prompt>pnpm storybook</CodeBlock.Prompt>
            </CodeBlock>
          </Showcase.Row>
        ))}
        <Showcase.Row label="symbol">
          <CodeBlock language="python">
            <CodeBlock.Title>Python</CodeBlock.Title>
            <CodeBlock.LineNumbers />
            <CodeBlock.Prompt symbol=">>>">{'for n in range(2):\n    print(n)'}</CodeBlock.Prompt>
            {'0\n1'}
          </CodeBlock>
        </Showcase.Row>
      </Showcase.Section>

      <Showcase.Section
        title="Collapse"
        description="collapsedLines 보다 긴 코드는 그만큼만 보이고 아래가 흐려집니다. 버튼으로 펼치고 접습니다."
      >
        <Showcase.Row label="collapsed">
          <CodeBlock language="tsx" collapsedLines={8}>
            <CodeBlock.Title>profile-form.tsx</CodeBlock.Title>
            <CodeBlock.LineNumbers />
            {FORM}
          </CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="expanded">
          <CodeBlock language="tsx" collapsedLines={8} defaultExpanded>
            <CodeBlock.Title>profile-form.tsx</CodeBlock.Title>
            <CodeBlock.LineNumbers />
            {FORM}
          </CodeBlock>
        </Showcase.Row>
      </Showcase.Section>

      <Showcase.Section
        title="Language"
        description="기본으로 담긴 언어는 서버 HTML 에서 이미 강조됩니다."
      >
        <Showcase.Row label="bash">
          <CodeBlock language="bash">{SAMPLES.bash}</CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="python">
          <CodeBlock language="python">{SAMPLES.python}</CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="json">
          <CodeBlock language="json">{SAMPLES.json}</CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="css">
          <CodeBlock language="css">{SAMPLES.css}</CodeBlock>
        </Showcase.Row>
        <Showcase.Row label="diff">
          <CodeBlock language="diff">{SAMPLES.diff}</CodeBlock>
        </Showcase.Row>
      </Showcase.Section>
    </Showcase>
  ),
};

export const NameTheFile: Story = {
  render: () => (
    <CodeBlock language="tsx">
      <CodeBlock.Title>save.tsx</CodeBlock.Title>
      {BUTTON}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`CodeBlock.Title` 은 파일 이름이나 설명을 판의 첫 줄에 적습니다. Title 과 `language` 가 figure 의 이름이 되고, 복사 버튼의 이름은 섞이지 않습니다.',
      },
    },
  },
  play: async ({ canvasElement, canvas }) => {
    await expect(canvasElement.querySelector('figcaption')).toHaveTextContent('save.tsxtsx');
    await expect(canvas.getByText('save.tsx').parentElement?.tagName).toBe('FIGCAPTION');
    await expect(codeOf(canvasElement).textContent).toBe(BUTTON);
  },
};

export const ShowTheFilePath: Story = {
  render: () => (
    <div className="w-80">
      <CodeBlock language="tsx">
        <CodeBlock.Title>packages/react/src/components/form/save.tsx</CodeBlock.Title>
        {BUTTON}
      </CodeBlock>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`CodeBlock.Title` 에 경로를 문자열로 넘기면 폴더는 흐리게, 파일 이름은 진하게 보입니다. 자리가 모자라면 폴더부터 말줄임표로 줄어 파일 이름이 남습니다.',
      },
    },
  },
  play: async ({ canvas, canvasElement }) => {
    const file = canvas.getByText('save.tsx');
    await expect(file.scrollWidth).toBe(file.clientWidth);
    await expect(canvasElement.querySelector('figcaption')).toHaveTextContent(
      'packages/react/src/components/form/save.tsxtsx',
    );
  },
};

export const CopyTheCode: Story = {
  render: () => (
    <CodeBlock language="bash">
      <CodeBlock.Title>설치</CodeBlock.Title>
      {INSTALL}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '언어 이름이 복사 버튼입니다. 블록을 가리키거나 버튼에 초점이 가면 아이콘이 펼쳐지고, 누르면 코드를 그대로 클립보드에 넣은 뒤 잠깐 체크와 "복사했습니다" 로 바뀝니다. Clipboard API 가 없는 곳에서는 언어 이름이 글자로 남습니다.',
      },
    },
  },
  play: async ({ canvas, userEvent }) => {
    const copied: string[] = [];
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    });
    await userEvent.click(await canvas.findByRole('button', { name: 'bash 복사' }));
    await waitFor(() => expect(copied).toEqual([INSTALL]));
    await expect(canvas.getByRole('status')).toHaveTextContent('복사했습니다');
    await expect(canvas.getByRole('button', { name: '복사했습니다' })).toHaveAttribute(
      'data-copied',
    );
  },
};

export const RenameTheCopyButton: Story = {
  render: () => (
    <CodeBlock language="bash">
      {INSTALL}
      <CodeBlock.Copy aria-label="명령어 복사" />
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`CodeBlock.Copy` 는 기본 버튼을 바꿀 때만 둡니다. `aria-label` 앞에 화면에 보이는 글자가 붙어 "bash 명령어 복사" 가 이름이 됩니다.',
      },
    },
  },
  play: async ({ canvas }) => {
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async () => {} },
    });
    await expect(await canvas.findByRole('button', { name: 'bash 명령어 복사' })).toBeVisible();
    await expect(canvas.getAllByRole('button')).toHaveLength(1);
  },
};

export const ShowLineNumbers: Story = {
  render: () => (
    <CodeBlock language="tsx">
      <CodeBlock.Title>save.tsx</CodeBlock.Title>
      <CodeBlock.LineNumbers />
      {BUTTON}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`CodeBlock.LineNumbers` 를 두면 줄 번호가 붙습니다. 번호는 `::before` 의 CSS counter 라 글자를 골라 복사해도, 스크린 리더로 읽어도 섞이지 않습니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    const code = codeOf(canvasElement);
    await expect(code.textContent).toBe(BUTTON);
    await expect(canvasElement.querySelector('figure')).toHaveAttribute('data-line-numbers');
    const firstLine = code.querySelector('[data-line="1"]')!;
    await expect(getComputedStyle(firstLine, '::before').content).toMatch(/^counter\(line\)/);
  },
};

export const HighlightChangedLines: Story = {
  render: () => (
    <CodeBlock language="tsx" highlight={[4, 6]}>
      <CodeBlock.Title>save.tsx</CodeBlock.Title>
      <CodeBlock.LineNumbers />
      {BUTTON}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`highlight` 에 1부터 세는 줄 번호를 넘기면 그 줄의 폭 전체에 옅은 바탕이 깔리고 왼쪽에 2px 막대가 섭니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    const highlighted = [...canvasElement.querySelectorAll('[data-highlighted]')].map((line) =>
      line.getAttribute('data-line'),
    );
    await expect(highlighted).toEqual(['4', '6']);
  },
};

export const ShowADiff: Story = {
  render: () => (
    <CodeBlock language="diff">
      <CodeBlock.Title>save.tsx</CodeBlock.Title>
      {SAMPLES.diff}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`language="diff"` 는 더한 줄과 뺀 줄의 폭 전체에 바탕을 깔고, `+` 와 `-` 를 왼쪽 2ch 칸에 둡니다. 복사하면 부호까지 넘긴 문자열 그대로 들어갑니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    const changed = [...canvasElement.querySelectorAll('[data-change]')].map((line) =>
      line.getAttribute('data-change'),
    );
    await expect(changed).toEqual(['deleted', 'inserted']);
    await expect(codeOf(canvasElement).textContent).toBe(SAMPLES.diff);
  },
};

export const ShowTerminalCommands: Story = {
  render: () => (
    <CodeBlock language="bash">
      <CodeBlock.Title>터미널</CodeBlock.Title>
      <CodeBlock.Prompt>pnpm add @gsainfoteam/ids-react @gsainfoteam/ids-css</CodeBlock.Prompt>
      {'Packages: +42\nDone in 3.1s'}
      <CodeBlock.Prompt>pnpm storybook</CodeBlock.Prompt>
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '명령을 `CodeBlock.Prompt` 로 감싸면 앞에 `$` 가 보이고, 감싸지 않은 글은 명령의 출력이 되어 흐리게 보입니다. 조각 사이의 줄바꿈은 저절로 들어갑니다. `$` 는 글자가 아니라 골라 복사해도 섞이지 않고, 복사 버튼은 명령만 복사합니다.',
      },
    },
  },
  play: async ({ canvas, canvasElement, userEvent }) => {
    const copied: string[] = [];
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    });
    await expect(codeOf(canvasElement).textContent).toBe(
      `${INSTALL}\n${INSTALL_OUTPUT}\npnpm storybook`,
    );
    await userEvent.click(await canvas.findByRole('button', { name: 'bash 복사' }));
    await waitFor(() => expect(copied).toEqual([`${INSTALL}\npnpm storybook`]));
  },
};

export const ChangeThePromptSymbol: Story = {
  render: () => (
    <CodeBlock language="python">
      <CodeBlock.Prompt symbol=">>>">{`
for n in range(2):
    print(n)
`}</CodeBlock.Prompt>
      {'0\n1'}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`symbol` 로 `$` 대신 다른 기호를 씁니다. 여러 줄 명령은 첫 줄에만 기호가 보이고, 다음 줄은 같은 폭만큼 들어갑니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    const symbols = [...canvasElement.querySelectorAll('[data-symbol]')];
    await expect(symbols.map((symbol) => getComputedStyle(symbol).visibility)).toEqual([
      'visible',
      'hidden',
    ]);
    await expect(codeOf(canvasElement).textContent).toBe('for n in range(2):\n    print(n)\n0\n1');
  },
};

export const PlaceItInACard: Story = {
  render: () => (
    <Card>
      <Card.Header>
        <Card.Title>설치</Card.Title>
        <Card.Description>두 패키지를 함께 설치합니다.</Card.Description>
      </Card.Header>
      <Card.Content>
        <CodeBlock variant="outline" language="bash">
          {INSTALL}
        </CodeBlock>
      </Card.Content>
    </Card>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`variant="outline"` 은 바탕을 칠하지 않고 테두리만 그립니다. Card 나 Editor 처럼 이미 면이 있는 곳에 씁니다.',
      },
    },
  },
};

export const ScrollALongLine: Story = {
  render: () => (
    <div className="w-80">
      <CodeBlock language="ts">{LONG_LINE}</CodeBlock>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '긴 줄은 ScrollArea 로 가로 스크롤하고, 넘친 쪽 끝 16px 이 흐려집니다. 넘치면 `<pre>` 가 Tab 멈춤을 받아 화살표로 스크롤합니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    const pre = () => canvasElement.querySelector('pre')!;
    await waitFor(() => expect(pre()).toHaveAttribute('tabindex', '0'));
    pre().focus();
    await expect(pre()).toHaveFocus();
  },
};

export const CollapseALongFile: Story = {
  render: () => (
    <CodeBlock language="tsx" collapsedLines={8}>
      <CodeBlock.Title>profile-form.tsx</CodeBlock.Title>
      <CodeBlock.LineNumbers />
      {FORM}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '`collapsedLines` 보다 긴 코드는 앞의 그 줄 수만 보이고 아래로 갈수록 흐려집니다. 아래 가운데의 버튼으로 펼치고 접습니다. 접혀 있어도 복사 버튼은 코드 전체를 복사합니다.',
      },
    },
  },
  play: async ({ canvasElement, canvas, userEvent }) => {
    const pre = () => canvasElement.querySelector('pre')!;
    const expand = canvas.getByRole('button', { name: '펼치기' });
    await expect(expand).toHaveAttribute('aria-expanded', 'false');
    await expect(expand).toHaveAttribute('aria-controls', pre().id);
    await expect(pre().scrollHeight).toBeGreaterThan(pre().clientHeight);

    await userEvent.click(expand);
    const collapse = canvas.getByRole('button', { name: '접기' });
    await expect(collapse).toHaveAttribute('aria-expanded', 'true');
    await expect(pre().scrollHeight).toBe(pre().clientHeight);

    await userEvent.click(collapse);
    await expect(canvas.getByRole('button', { name: '펼치기' })).toHaveFocus();
  },
};

export const ColorTheSyntax: Story = {
  render: () => <CodeBlock language="tsx">{`const answer = 42; // 답`}</CodeBlock>,
  parameters: {
    docs: {
      description: {
        story:
          '`language` 를 주면 조각마다 `data-token` 이 붙고, 색은 IDS 토큰입니다. keyword 는 primary, 함수는 tertiary, 속성과 태그는 secondary, 문자열은 success, 숫자는 warning 입니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    const tokenOf = (text: string) =>
      [...canvasElement.querySelectorAll('[data-token]')].find(
        (element) => element.textContent === text,
      );
    await expect(tokenOf('const')).toHaveAttribute('data-token', 'keyword');
    await expect(tokenOf('42')).toHaveAttribute('data-token', 'number');
    await expect(tokenOf('// 답')).toHaveAttribute('data-token', 'comment');
  },
};

export const LoadMoreLanguages: Story = {
  render: () => (
    <CodeBlock language="rust">
      <CodeBlock.Title>main.rs</CodeBlock.Title>
      {RUST}
    </CodeBlock>
  ),
  parameters: {
    docs: {
      description: {
        story:
          'C, C++, C#, Dart, Dockerfile, Go, GraphQL, INI, Java, Kotlin, Lua, Makefile, Objective-C, PHP, Ruby, Rust, SCSS, Swift, TOML 은 처음 쓸 때 따로 불러옵니다. 그때까지, 그리고 서버 HTML 에서는 강조 없이 보입니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    await waitFor(() =>
      expect(
        [...canvasElement.querySelectorAll('[data-token="keyword"]')].map((t) => t.textContent),
      ).toContain('fn'),
    );
    await expect(codeOf(canvasElement).textContent).toBe(RUST);
  },
};

export const ShowPlainText: Story = {
  render: () => <CodeBlock>{'로그를 그대로 보입니다.\n  들여쓰기도 그대로입니다.'}</CodeBlock>,
  parameters: {
    docs: {
      description: {
        story:
          '`language` 를 주지 않거나 모르는 언어면 강조 없이 보입니다. `language` 가 없으면 복사 버튼은 블록을 가리킬 때 아이콘으로 나옵니다. 앞뒤 빈 줄 하나는 지웁니다.',
      },
    },
  },
  play: async ({ canvasElement }) => {
    await expect(canvasElement.querySelector('[data-token]')).toBeNull();
    await expect(canvasElement.querySelector('figcaption')).toBeNull();
  },
};

export const RightToLeft: Story = {
  tags: ['verification'],
  render: () => (
    <div dir="rtl" className="w-80">
      <CodeBlock language="ts">
        <CodeBlock.Title>src/query.ts</CodeBlock.Title>
        {LONG_LINE}
      </CodeBlock>
    </div>
  ),
  play: async ({ canvas, canvasElement }) => {
    const plate = canvasElement.querySelector('figure')!.getBoundingClientRect();
    const title = canvas.getByText('query.ts').getBoundingClientRect();
    const firstLine = canvasElement.querySelector('[data-line="1"]')!.getBoundingClientRect();
    await expect(title.left - plate.left).toBeLessThan(plate.width / 2);
    await expect(firstLine.left).toBeCloseTo(plate.left, 0);
  },
};
