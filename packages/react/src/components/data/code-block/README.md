# CodeBlock

여러 줄 코드를 구문 강조와 복사 버튼과 함께 보입니다. AI 답 속 코드, 설치 명령, 문서의 예시에 씁니다.

- **블록만.** 문장 속 짧은 코드는 지금처럼 `<code className="font-mono">` 로 씁니다.
- **서버 HTML 에서 이미 강조.** 강조는 [refractor](https://github.com/wooorm/refractor)(Prism 문법)가 렌더 중에 동기로 합니다. 클라이언트에서 다시 칠하지 않고, 깜빡이지 않습니다.
- **IDS 토큰 색.** 조각의 색은 IDS 토큰입니다. 테마와 다크 모드를 따릅니다.
- **판 하나.** 테두리도 선도 없는 회색 판에 제목, 언어 이름, 코드가 함께 놓입니다.
- **언어 이름이 복사 버튼.** 오른쪽 위의 언어 이름을 누르면 코드를 그대로 클립보드에 넣습니다. 줄 번호는 들어가지 않습니다.
- **가로 스크롤은 ScrollArea.** 긴 줄은 줄을 바꾸지 않고 OS 막대 대신 IDS 막대로 스크롤합니다.

```tsx
import { CodeBlock } from '@gsainfoteam/ids-react';

<CodeBlock language="tsx">{code}</CodeBlock>

<CodeBlock language="tsx" highlight={[3, 4]}>
  <CodeBlock.Title>button.tsx</CodeBlock.Title>
  <CodeBlock.LineNumbers />
  {code}
</CodeBlock>
```

## 크기

- **fill.** CodeBlock 은 부모의 폭을 채우고(`w-full min-w-0`), 높이는 코드 줄 수만큼입니다. 폭은 CodeBlock 을 감싼 요소가 정합니다.

```tsx
<div className="w-full max-w-2xl">
  <CodeBlock language="tsx">{code}</CodeBlock>
</div>
```

- 가로 flex 안에서는 CodeBlock 을 담은 flex 항목에 `min-w-0` 을 줍니다. 그러지 않으면 그 항목이 가장 긴 줄만큼 넓어집니다.
- 높이를 줄이려면 `collapsedLines` 로 접습니다. 부모가 높이를 정해도 CodeBlock 은 세로로 스크롤하지 않습니다.

## 구성

```tsx
<figure>                              {/* 루트. figcaption 이 이름이 된다 */}
  <figcaption>Title · language</figcaption>
  <button aria-label="tsx 복사">tsx</button>
  <pre>                               {/* ScrollArea.Viewport */}
    <code>
      <span>...</span>                {/* 줄마다 하나 */}
      ...
    </code>
  </pre>
</figure>
```

- `CodeBlock.Title` 과 `language` 가 `<figcaption>` 이 됩니다. 언어 이름은 화면에서는 복사 버튼에만 보이고, figcaption 에는 스크린 리더용 글자로 남아 figure 의 이름이 됩니다. 둘 다 없으면(`language` 가 `text`) figcaption 이 없습니다.
- 복사 버튼은 figcaption 밖에 둡니다. 안에 두면 figure 의 이름에 "복사" 가 섞입니다.
- Title 이 없으면 첫 줄 오른쪽을 버튼 폭만큼 비웁니다. 끝까지 스크롤하면 글자가 버튼에 가리지 않고, 그 전에는 버튼 왼쪽에서 흐려지며 밑으로 들어갑니다.
- 제목 줄, 버튼, `<pre>` 는 `dir="ltr"` 입니다. 오른쪽에서 왼쪽으로 쓰는 페이지에서도 코드는 왼쪽부터 쓰고 버튼은 오른쪽에 있어, 버튼이 줄의 시작을 덮지 않습니다.

## 코드 넘기기

```tsx
<CodeBlock language="bash">{'pnpm install'}</CodeBlock>

<CodeBlock language="ts">{`
const answer = 42;
`}</CodeBlock>                     // 앞뒤 빈 줄 하나씩은 지운다
```

- `children` 은 코드 문자열과 선택 파트(`CodeBlock.Prompt`, `CodeBlock.Title`, `CodeBlock.LineNumbers`, `CodeBlock.Copy`)입니다. Prompt 는 쓴 자리에, 나머지 파트는 어느 자리에 두어도 정해진 곳에 그립니다. 문자열이 여럿이면 이어 붙입니다.
- 템플릿 리터럴을 줄을 바꿔 열고 닫아도 되게 맨 앞과 맨 뒤의 줄바꿈 하나씩은 지웁니다. `\r\n` 은 `\n` 으로 바꿉니다.
- 다른 요소를 넣으면 개발 빌드에서 경고하고 그리지 않습니다.

## 언어

```tsx
<CodeBlock language="tsx" />    // 기본으로 담긴 언어. 서버 HTML 에서 강조된다
<CodeBlock language="rust" />   // 처음 쓸 때 불러오는 언어
<CodeBlock language="text" />   // 기본. 강조하지 않는다
```

| 묶음        | 언어 (별칭)                                                                                                                                                |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 기본        | `bash` (`sh`, `shell`), `css`, `diff`, `javascript` (`js`), `json`, `jsx`, `markdown` (`md`), `markup` (`html`, `xml`, `svg`), `python` (`py`), `sql`, `tsx`, `typescript` (`ts`), `yaml` (`yml`) |
| 불러오는 것 | `c`, `cpp`, `csharp` (`cs`), `dart`, `docker` (`dockerfile`), `go`, `graphql`, `ini`, `java`, `kotlin` (`kt`), `lua`, `makefile`, `objectivec` (`objc`), `php`, `ruby` (`rb`), `rust`, `scss`, `swift`, `toml` |

- 대소문자는 가리지 않습니다. 별칭은 refractor 의 것입니다.
- 기본 묶음은 `import { CodeBlock }` 에 함께 들어갑니다(약 24 kB gzip). AI 답에서 가장 자주 나오는 언어입니다.
- 불러오는 묶음은 위 표의 언어를 처음 그릴 때 `import()` 로 한 번 불러옵니다(약 15 kB gzip). 그때까지, 그리고 서버 HTML 과 hydration 첫 그림에서는 강조 없이 보이고, 불러오면 그 언어를 쓴 모든 CodeBlock 이 다시 칠해집니다. 서버와 클라이언트의 첫 HTML 이 같아서 hydration 이 어긋나지 않습니다. 표에 없는 이름(오타, Prism 에 없는 언어)은 묶음을 받지 않고 일반 텍스트로 남습니다.
- 두 묶음 어디에도 없는 언어는 강조 없이 보입니다. 이름(`language`)은 그대로 복사 버튼과 figcaption 에 나옵니다.
- `text`, `plain`, `plaintext`, `txt` 는 강조하지 않고 이름으로도 적지 않습니다.

## 색

| 종류          | Prism 토큰                                          | 색                     |
| ------------- | --------------------------------------------------- | ---------------------- |
| `comment`     | comment, prolog, doctype, cdata                     | `text-neutral`, 기울임     |
| `keyword`     | keyword, atrule, rule, important                    | `text-primary`       |
| `string`      | string, char, attr-value, regex, url                | `text-success`       |
| `number`      | number, boolean, constant, symbol                   | `text-warning`       |
| `function`    | function, class-name, builtin                       | `text-tertiary`      |
| `property`    | property, attr-name, variable                       | `text-secondary`     |
| `tag`         | tag, selector, namespace                            | `text-secondary`     |
| `punctuation` | punctuation, operator                               | `text-neutral`             |
| `inserted`    | inserted (diff 의 `+`)                              | `text-success`       |
| `deleted`     | deleted (diff 의 `-`)                               | `text-danger`        |

- 한 조각에 여러 Prism 토큰이 겹치면 가장 안쪽 토큰, 그 안에서는 먼저 적힌 클래스를 씁니다.
- 문법 색은 테마의 세 브랜드 색(primary, secondary, tertiary)과 success, warning 입니다. 브랜드 색을 바꾸면 코드 색도 따라 바뀝니다. diff 의 `+`, `-` 만 의미 색(success, danger)을 씁니다.
- 판(`bg-neutral-soft`), 강조한 줄, diff 바탕(`bg-X-soft`) 위에서 이 색들은 역할 규칙대로 APCA Lc 60 을 넘습니다.

## 제목

```tsx
<CodeBlock language="tsx">
  <CodeBlock.Title>src/components/button.tsx</CodeBlock.Title>
  {code}
</CodeBlock>
```

- `CodeBlock.Title` 은 판의 첫 줄에 놓이는 `<span>` 입니다. 파일 이름, 터미널처럼 짧은 이름을 적습니다. 길면 한 줄에서 말줄임표로 자릅니다.
- 글자는 코드와 같은 고정폭이고 아래에 선이 없습니다.
- `children` 이 공백 없는 경로 문자열이면 폴더는 `text-neutral`, 파일 이름은 `text-neutral-strong` 으로 나눠 그립니다. 자리가 모자라면 폴더부터 줄어듭니다. 문장이나 요소를 넘기면 나누지 않고 그대로 그립니다.
- `className`, `style` 과 `<span>` 속성을 받습니다.

## 줄 번호와 강조

```tsx
<CodeBlock language="tsx">
  <CodeBlock.LineNumbers />
  {code}
</CodeBlock>

<CodeBlock language="tsx" highlight={[3, 4]}>{code}</CodeBlock>   // 1부터 세는 줄 번호
```

- `CodeBlock.LineNumbers` 를 두면 줄 번호가 붙습니다. 파트 자체는 아무것도 그리지 않고, 루트가 줄마다 번호를 붙입니다.
- 줄 번호는 `::before` 의 CSS counter 입니다(`content: counter(line) / ''`). 글자가 아니라서 골라 복사해도 섞이지 않고, 대체 텍스트가 빈 문자열이라 스크린 리더도 읽지 않습니다.
- 번호 칸의 폭은 줄 수의 자릿수(`--code-block-digits`, `ch` 단위)입니다.
- 강조한 줄은 폭 전체에 깔리는 `currentColor` 6% 바탕(`state-hover`)과 왼쪽 2px 막대로 보입니다. 강제 색 모드에서는 막대가 남습니다.

## diff

```tsx
<CodeBlock language="diff">{`- const size = 'sm';
+ const size = 'tiny';`}</CodeBlock>
```

- 더한 줄은 `bg-success-soft`, 뺀 줄은 `bg-danger-soft` 가 폭 전체에 깔립니다.
- `+`, `-` 와 문맥 줄의 공백은 왼쪽 2ch 칸에 놓입니다. 부호 뒤에 공백이 있는 diff 와 `git diff` 처럼 없는 diff 모두 코드의 시작이 맞습니다.
- `@@` 같은 머리글도 같은 칸만큼 들어가 있습니다.
- 부호는 글자라서 복사하면 넘긴 문자열 그대로 들어갑니다.

## 프롬프트

```tsx
<CodeBlock language="bash">
  <CodeBlock.Prompt>pnpm add @gsainfoteam/ids-react</CodeBlock.Prompt>
  {'Packages: +42\nDone in 3.1s'}
  <CodeBlock.Prompt>pnpm storybook</CodeBlock.Prompt>
</CodeBlock>

<CodeBlock language="python">
  <CodeBlock.Prompt symbol=">>>">{'for n in range(2):\n    print(n)'}</CodeBlock.Prompt>
  {'0\n1'}
</CodeBlock>
```

- `CodeBlock.Prompt` 로 감싼 글은 명령이고, 감싸지 않은 글은 출력입니다. Prompt 가 하나도 없으면 전부 코드입니다.
- Prompt 하나가 명령 하나입니다. Prompt 와 출력 사이에는 줄바꿈이 저절로 들어갑니다. 앞뒤 빈 줄은 조각마다 하나씩 지웁니다.
- 여러 줄 명령은 첫 줄에만 기호가 보이고, 다음 줄은 같은 폭만큼 들어갑니다.
- 기호는 CSS 로 그립니다. 글자를 골라 복사해도 섞이지 않고, 스크린 리더도 읽지 않습니다.
- 복사 버튼은 명령만 줄을 나눠 복사합니다. 글자를 직접 골라 복사하면 출력도 들어갑니다.
- 명령은 `language` 로 강조하고, 출력은 강조 없이 `text-neutral` 로 보입니다. 명령은 `<kbd>`, 출력은 `<samp>` 입니다.
- 줄 번호, `highlight`, `collapsedLines` 는 명령과 출력의 모든 줄을 함께 셉니다.
- `children` 은 문자열입니다. 요소를 넣으면 개발 빌드에서 경고하고 그리지 않습니다.

## 넘침

```tsx
<CodeBlock language="ts" />   // 긴 줄은 가로로 스크롤한다
```

- 가로 스크롤은 `ScrollArea` 의 `orientation="horizontal"` 이고 `<pre>` 가 viewport 입니다. 넘치면 `<pre>` 가 Tab 멈춤(`tabIndex={0}`)을 받아 화살표 키로 스크롤합니다.
- 넘친 쪽 끝 16px 은 mask 로 흐려져, 더 있다는 것을 막대 없이도 알 수 있습니다. 막대는 ScrollArea 기본(`hover`)이라 가리키거나 스크롤할 때 나옵니다.
- 강조한 줄과 diff 의 바탕은 스크롤한 폭 끝까지 이어집니다. `<code>` 가 가장 긴 줄의 폭(`w-fit min-w-full`)입니다.
- 줄은 바꾸지 않습니다(`white-space: pre`).
- CodeBlock 은 세로로 스크롤하지 않습니다. 긴 코드는 아래처럼 접습니다.

## 접기

```tsx
<CodeBlock language="tsx" collapsedLines={8} />                 // 8줄보다 길면 접힌 채로 시작
<CodeBlock language="tsx" collapsedLines={8} defaultExpanded />
<CodeBlock language="tsx" collapsedLines={8} expanded={open} onExpandedChange={setOpen} />
```

- 코드가 `collapsedLines` 보다 길면 그 줄 수만 보이고, 아래 네 줄에 걸쳐 흐려집니다. 짧으면 아무것도 바꾸지 않습니다.
- 흐려진 아래 가운데에 겹친 `IconButton`(transparent, tiny, 아이콘 20px)이 아래 chevron("펼치기")과 위 chevron("접기")을 오갑니다. 숨은 줄 수는 쓰지 않습니다.
- 버튼에 `aria-expanded` 와 `aria-controls`(`<pre>`)가 붙어, 스크린 리더는 펼침 상태를 따로 읽습니다.
- 접을 때 버튼이 화면 밖으로 밀려나면 버튼이 보이게 스크롤합니다.
- 줄 수는 서버에서 셉니다. 서버 HTML 부터 접힌 채로 오고, 크기를 재지 않아 hydration 뒤에 높이가 바뀌지 않습니다.
- 접혀 있어도 복사 버튼은 코드 전체를 복사합니다.

## 복사

```tsx
<CodeBlock language="bash">
  {command}
  <CodeBlock.Copy aria-label="명령어 복사" />   {/* 바꿀 때만 둔다 */}
</CodeBlock>
```

- 버튼은 언어 이름을 적은 26px 알약입니다. 평소에는 이름만 보이고, 블록을 가리키거나 버튼에 초점이 가면 왼쪽에 14px 아이콘이 펼쳐집니다.
- 터치 화면(`hover: none`)에서는 아이콘이 늘 보이고 누르는 영역이 44px 입니다.
- 언어 이름이 없으면 아이콘만 있습니다. 블록을 가리키거나 초점이 갈 때, 터치 화면에서는 늘 보입니다.
- 이름은 "tsx 복사" 처럼 화면에 보이는 글자로 시작합니다(WCAG 2.5.3). `aria-label` 을 주면 그 앞에 보이는 글자를 붙이고, 이미 들어 있으면 그대로 씁니다. 언어 이름이 없으면 "복사" 입니다.
- 복사하면 1.5초 동안 체크와 "복사했습니다" 를 적은 진한 알약이 되고, `role="status"` 로 알립니다.
- 복사하는 것은 넘긴 코드 문자열 그대로입니다. 줄 번호도 강조도 들어가지 않습니다. `CodeBlock.Prompt` 가 있으면 명령만 복사합니다.
- 언어 이름은 서버 HTML 부터 같은 자리에 글자로 있고, hydration 뒤에 `navigator.clipboard.writeText` 가 있으면 버튼이 됩니다. 자리가 밀리지 않습니다. 없는 곳(보안 컨텍스트가 아닌 http)에서는 글자로 남습니다.
- `children` 에 아이콘을 넣으면 그 아이콘을 씁니다. `onClick` 은 복사 전에 불리고 `preventDefault` 하면 복사하지 않습니다.

## 모양

```tsx
<CodeBlock variant="soft" />      // 기본. 회색 판
<CodeBlock variant="outline" />   // 바탕 없이 테두리만. Card, Editor 안에 쓴다
```

- `soft` 는 `bg-neutral-soft` 판 하나입니다. 테두리, 그림자, 구분선이 없습니다.
- `outline` 은 바탕을 칠하지 않습니다. 페이지, Card, Editor 처럼 놓인 면의 색이 그대로 비칩니다.
- 모서리는 `container`(16px)이고 안쪽 여백은 좌우 16px, 위아래 14px 입니다.
- 글자는 `font-mono` 14px, 줄 높이 24px 입니다.
- 강제 색 모드에서는 판의 바탕 대신 1px 테두리가 보입니다.
- 움직임 줄이기에서는 아이콘이 펼쳐지는 움직임이 없습니다.

## 상태

- 앱이 읽는 상태는 펼침 하나입니다. `expanded` / `defaultExpanded` / `onExpandedChange` 로 읽고 바꿉니다.

## Props

| Property      | Type                                           | Default     |
| ------------- | ---------------------------------------------- | ----------- |
| `children`    | `string` (코드), 그리고 선택 파트 `Prompt`, `Title`, `LineNumbers`, `Copy` | -           |
| `language`    | `string`                                       | `'text'`    |
| `highlight`   | `number[]` (1부터 세는 줄 번호)                | -           |
| `variant`     | `'soft' \| 'outline'`                          | `'soft'`    |
| `collapsedLines` | `number` (접었을 때 보이는 줄 수)           | -           |
| `expanded`    | `boolean`                                      | -           |
| `defaultExpanded` | `boolean`                                  | `false`     |
| `onExpandedChange` | `(expanded: boolean) => void`             | -           |

## 파트

| 파트          | 기본 / 동작                                                              |
| ------------- | ------------------------------------------------------------------------ |
| `Title`       | 판의 첫 줄에 놓이는 `<span>`. 없으면 코드가 첫 줄에서 시작한다            |
| `Prompt`      | 명령 하나. `symbol`(기본 `$`)을 앞에 그린다. `<kbd>` 속성을 받는다. 없으면 전부 코드 |
| `LineNumbers` | 두면 줄 번호를 붙인다. 아무것도 그리지 않는다. 없으면 번호 없음           |
| `Copy`        | 언어 이름을 적은 복사 버튼. 없으면 기본 버튼. `CodeBlock.Copy.Props` 로 받는다      |
