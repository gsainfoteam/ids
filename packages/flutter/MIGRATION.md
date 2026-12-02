# ids_flutter 컴포넌트 재구축

임시 문서. 마이그레이션이 끝나면 삭제하고, [RULES.md](RULES.md)의 이 문서 링크도 지운다. 설계 원칙은 [IDS Architecture.md](../../IDS%20Architecture.md).

## 원칙

- 컴포넌트의 존재 여부와 조립 구조는 FE(`packages/react`)를 따른다. FE에 없는 컴포넌트는 먼저 만들지 않는다.
- 컴포넌트 하나마다 커밋 하나, widgetbook usecase 동반. 여러 컴포넌트를 한 브랜치에 모아 PR로 올린다.

| 무엇              | 기준                    | 예                                                       |
| ----------------- | ----------------------- | -------------------------------------------------------- |
| 시각값            | **Figma**, 없으면 React | 높이, padding, radius, 색, 상태별 알파, 모션 duration    |
| 구조 · API · 상태 | **React**               | prop 이름, 서브컴포넌트 조립, 상태 집합, 그룹 전파 규칙  |
| 플랫폼 대응       | **이 문서**             | `focusVisible` 판정, `strokeAlignInside`, Semantics 주입 |

- Figma(Infoteam Design System)에는 Action, Form 페이지만 있다. 그 밖의 컴포넌트는 React 값을 쓴다.
- Notion이나 `IDS Architecture.md`가 코드와 다르면 위 표의 기준을 따른다.

## 기준 커밋

컴포넌트를 지우기 직전 상태. 이전 코드는 여기서 본다.

```bash
git show ed74578:packages/flutter/lib/src/components/
git show ed74578:packages/flutter/example/lib/components/card_usecase.dart
```

## 결정 사항

- **이름.** 컴포넌트에는 `Ids` prefix를 붙이지 않는다. 생성 토큰 타입과 `IdsProvider`·`IdsScope`·`IdsTheme` 같은 테마 타입에만 붙인다. Flutter SDK·Material과 이름이 겹치면 사용하는 쪽이 `as ids`로 import한다.
- **상태.** `Interactive`가 상태를 감지하고, 컴포넌트는 hover·press를 state layer로 표현한다. 배경 위에 전경색(React의 `currentColor`)을 `IdsStateOpacity.hover`(0.06), `.press`(0.1)로 덮는다. React `state-layer`와 같은 계산이다. StateMask 위젯은 만들지 않는다. `Interactive`는 상태만 내보내고, state layer·focus ring·disabled는 control surface 값이 정한다. React의 `useInteractive` / `control-surface.ts`와 같은 분리다. Flutter에는 `:focus-visible`이 없으므로 `TextField`도 `Interactive`를 쓴다.
- **토큰.** 색, 모서리, 치수, 글자는 `IdsProvider.of(context)`에서 읽는다. 색은 `colors`의 역할(`bgNeutralSoft` `textNeutral` `borderNeutral` …), 모서리는 `shape(radius: radius.x)`(테마가 round면 둥근 사각형, squircle이면 `RoundedSuperellipseBorder`. 반지름 숫자는 둘이 같다), 치수는 `dimension(값)`, 글자는 `textStyle(IdsTypography.x, color:)`다. React가 spacing 눈금으로 쓰는 값은 `dimension`을 거쳐 테마 `scale`을 따르고, px로 쓰는 값(테두리, 링 두께)은 거치지 않는다. 컴포넌트 치수는 각 컴포넌트 안의 상수로 둔다. 상태 알파는 core의 `tokens/state.tokens.json`에 있고 `pnpm codegen`이 `IdsStateOpacity`로 쓴다. 손으로 적지 않는다.
- **enum.** 여러 컴포넌트가 공유하는 축(`IdsSize` `IdsVariant`, React가 `internal/`이나 `tokens/`에 둔 타입)은 `packages/core/config/enums.json`에서 생성한다. 이 표의 이름은 소문자 한 단어여야 한다. 컴포넌트 하나만 쓰는 축(React가 그 컴포넌트 폴더에 둔 타입)은 그 컴포넌트 파일의 enum으로 두고, 값은 React와 같게 한다. Flutter가 새 값을 정하지 않는다.
- **`colorScheme`.** 컴포넌트 색은 `colorScheme` prop이고 값은 `primary` `secondary` `tertiary` `neutral` `danger` `success` `warning` `info`다. React처럼 컴포넌트 파일의 enum(`BadgeColorScheme`)으로 둔다. 이름이 `colors`의 계열 이름과 같아서 역할을 `colors['bg-$name-solid']`, `colors['bg-$name-soft']`로 읽는다. neutral의 `text-scheme`은 `textNeutralStrong`이다.
- **아이콘.** 기본 아이콘(Avatar fallback, Empty media 등)은 Material Icons를 쓴다.
- **progressbar.** Flutter의 `SemanticsRole.progressBar`는 `value`가 숫자(3.44부터는 `65%` 꼴도)여야 해서 `getValueLabel`이 만든 값 문장(`2.3 MB / 8.0 MB`)을 담지 못한다. `Progress`는 역할 없이 `label`과 값 문장 `value`로 읽혀서, 스크린 리더가 `65%`, `2.3 MB / 8.0 MB`처럼 화면과 같은 말을 한다. React의 `Progress.Indicator`는 `className`·`asChild`를 받으려고 둔 파트라서 Flutter에는 없고, 채움은 `ProgressTrack`이 그린다. 머리글에서는 React처럼 라벨이 먼저 말줄임으로 줄고, 값 문장이 머리글 전체보다 길면 React는 넘쳐 그리지만 Flutter는 머리글 폭에서 말줄임으로 끝낸다.
- **Radio.** `Radio`는 `RadioGroup` 안에서만 쓴다. React가 그룹 없이 쓸 때 기대는 native `name` 묶음이 Flutter에는 없다. 라벨은 `label` 슬롯으로 받아 줄 전체가 눌리고 라디오의 이름이 된다(React의 `<Label>` 감싸기). 그룹은 `value`와 `onChanged`로 제어하고, `onChanged`가 null이면 비활성이다. 화살표 키, Tab이 고른 항목에 멈추는 순서, radiogroup 시맨틱스는 Flutter의 `widgets.RadioGroup`을 그대로 쓰고 Home·End만 더한다. `readOnly`와 `invalid`는 그룹에 준다. `Field`의 `size`, `invalid`, `disabled`를 따르고, Field가 비활성이면 흐리게 하는 건 Field 한 번이다. 포커스는 그룹의 `focusNode`·`autofocus`로 주고, 그룹이 받으면 고른 항목, 없으면 첫 활성 항목으로 넘긴다(React의 `forwardRootFocusToRadio`). 그룹 자신은 Tab 순서에 들지 않는다. 고른 항목이 비활성이면 Tab은 첫 활성 항목으로 들어가고, 비활성 항목은 고른 모양을 그대로 둔다. 그룹의 이름(`semanticLabel`)과 SDK가 만드는 radioGroup 역할은 시맨틱스 노드 두 개에 나뉜다. SDK 위젯을 쓰는 한계다. RTL에서는 좌우 화살표를 화면 방향에 맞춰 뒤집는다.
- **Slider.** `Slider(value:)`와 `Slider.range(values: RangeValues)` 두 생성자다. Material의 `Slider`와 이름이 같다. 끄는 동안은 `onChanged`, 끝나면 `onChangeEnd`(React `onValueCommit`)가 한 번 불린다. 끝난 입력이 마지막 `onChanged`와 같은 프레임이면 `onChangeEnd`는 그 프레임 뒤에 Slider가 그린 값으로 불린다(React의 commit). 그래서 부모가 거부한 값은 commit되지 않는다. 끄는 도중에 `readOnly`가 되면 비활성이 될 때처럼 `onChangeEnd` 없이 끝난다. 자식 없는 `SliderMarks()`는 step마다 눈금을 긋되, 눈금이 1px에 2개를 넘으면 n번째 step마다 긋는다. `useSlider`의 `formatLabel`·`largeStep`은 Slider 파라미터이고, `Slider.Thumb`의 `aria-label`은 `Slider.range`의 `thumbSemanticLabels`(`(start:, end:)` 레코드)이고, `minStepsBetweenThumbs`도 `Slider.range`의 파라미터다. 시각값은 Figma를 따른다: 높이 44·32, thumb 중심이 트랙 길이 × 비율, 흰 thumb(Switch thumb과 같은 `bgSwitchThumb`라 dark에서는 `bg-neutral-solid`, 테두리 `border-neutral-strong`), 말풍선은 hover·키보드 포커스·끄는 동안 뜬다. marks는 Figma에 없어서 React처럼 thumb 가장자리에서 4px 떨어져 놓이고, 44·32 터치 영역의 남는 여백과 겹친다. 트랙을 직접 칠하는 디자인(ColorPicker)은 그때 더한다. 세로 Slider는 176px보다 낮은 높이를 받으면 개발 빌드에서 경고한다. React는 부모보다 길게 넘쳐 그리지만, Flutter에서 부모 밖으로 그린 부분은 눌리지 않아서 넘쳐 그리지 않는다.
- **Rating.** 포커스는 Rating 하나에 멈추고 화살표·Home·End·숫자 키로 점수를 바꾼다. 시맨틱스는 조절 가능한 값(slider)이다. React는 점수마다 native 라디오인 radiogroup이지만, 모바일 스크린 리더에서는 위아래로 쓸어 바꾸는 쪽이 자연스럽다. `readOnly`는 이름과 점수를 한 번에 읽는 그림이다. 기본 별은 Figma의 별 경로를 그린다. ↑는 점수를 올리고 ↓는 내린다(slider와 같다). React의 native 라디오는 반대로 움직이고, 최대에서 0으로 넘어가는 순환도 Flutter에는 없다.
- **ScrollArea.** 막대는 IDS가 직접 그리고 플랫폼 스크롤바와 Android overscroll 효과는 끈다. `ScrollAreaScrollbar`, `ScrollAreaCorner`, `ScrollAreaViewport`는 `children`에 두는 파트다. React처럼 내용 뒤에 선언한 막대는 기본 자리(끝, 아래), 앞에 선언한 막대는 반대편에 서고, `orientation`이 없으면 선언한 막대의 방향으로 스크롤한다. `child` 하나만 주는 짧은 형태도 그대로다. `ScrollAreaViewport`는 앱의 `ListView` 같은 스크롤 위젯을 감싸지 않고 그대로 쓰므로 controller는 그 위젯에 준다. `ScrollArea.controller`는 ScrollArea가 만드는 스크롤의 스크롤하는 축(both면 세로)에 붙는다. `both`는 두 겹의 스크롤이라 한 번에 한 축만 움직인다. 아래로 내릴 때 옆으로 새지 않게 하려는 선택이다. `fade`는 흐릴 축(`x`, `y`, `both`)이다. 흐리는 축에서 키보드로 옮긴 포커스가 흐린 띠 안에 서면 띠 밖까지 더 스크롤한다(React의 `scroll-padding`). 고정된 가장자리(Table의 머리글) 밑에 서도 그 아래까지 스크롤하고, 이건 흐리지 않는 축에서도 한다. React의 `scroll-padding`은 흐린 띠만 덮어서 sticky 머리글이 포커스를 가릴 수 있다. 머리글 안의 컨트롤에 포커스가 가면 맞추지 않는다. 앱이 직접 부른 `Scrollable.ensureVisible`은 맞추지 않는다. 휠은 ScrollArea가 스크롤하고 넘치는 축에서만 바깥으로 넘어가지 않는다. 터치로는 엄지 둘레 48px 안을 0.1초 누른 뒤 끈다(`CupertinoScrollbar`와 같다). 바로 쓸면 내용이 스크롤되어, 가장자리에서 연달아 쓸어 올릴 때 엄지가 잡히지 않는다. 터치는 막대를 지나 내용에 닿으므로 React와 달리 터치로 트랙을 눌러 한 쪽씩 넘기지 않는다. 마우스는 React와 같다. `reverse: true`인 목록은 막대도 끝에서 시작한다. 넘치는데 안에 포커스를 받을 위젯이 없으면 ScrollArea가 Tab 멈춤이 되고, 화살표 50px, PageUp·PageDown·Space 87.5%, Home·End로 움직인다. `ScrollArea.Thumb`과 상태 함수(`className`, `style`)는 custom-design 전용이라 없다. 둥근 모서리 안쪽 inset은 IDS 컨테이너가 반지름을 알려 줄 때만 한다(지금은 Table 테두리).
- **Table.** SDK `Table` 대신 IDS의 grid로 칸을 놓는다. `TableHead`·`TableCell`의 `colSpan`·`rowSpan`, 늘 위에 붙는 머리글 행(표가 높이 제한 안에서 세로로 스크롤할 때), 표·행·열 머리글 시맨틱스(`semanticLabel`이 표 이름)를 이 grid가 맡는다. 이름이 SDK `Table`·`TableRow`·`TableCell`과 같아서 둘 다 쓰는 파일은 한쪽을 `hide`하거나 `as ids`로 가져온다. `auto` 레이아웃은 칸마다 내용 폭을 재고, 남는 폭은 CSS처럼 열의 내용 폭에 비례해 나누며, 좁으면 `TableCell`의 글자를 먼저 줄바꿈한 뒤 가로로 스크롤한다. `TableHead`의 라벨은 React의 `whitespace-nowrap`처럼 줄바꿈하지 않아서 그 열은 라벨 한 줄 폭보다 좁아지지 않는다. 폭을 스스로 정하지 못하는 위젯(`LayoutBuilder`를 쓰는 Slider, 다른 Table)은 `SizedBox`로 폭을 주거나 `fixed` 레이아웃에 넣는다. 선은 React의 `border-separate`처럼 칸 안에서 1px를 차지한다(몸통 행 41px, 몸통 마지막 행은 선 없이 40px). 캡션은 표와 같은 스크롤 영역 안에 있어 가로로 함께 넘어간다. 행의 `onPressed`는 몸통 행에서만 누를 수 있고, 행은 버튼이 아니라서 스크린 리더는 행 안의 버튼으로 같은 동작에 닿는다. React의 `<colgroup><col style={{width}}>`는 `Table(columnWidths: [200, null])`이다. 값이 있는 열은 그 폭이고 나머지는 `auto`면 내용으로, `fixed`면 남은 폭을 똑같이 나눈다. `auto`에서 여러 열에 걸친 칸이 더 넓어야 하면 값이 없는 열만 넓어진다. 모든 열에 값이 있고 표가 더 넓으면 그 비율대로 늘어난다. `fixed`에서 값이 없는 열은 적어도 64px을 받고, 고정 열과 합쳐 표보다 넓으면 옆으로 스크롤한다. 행마다 모든 열을 칸으로 채운다(빈 자리는 `colSpan`·`rowSpan`으로 메운다). 칸이 겹치거나 빈 열이 있으면 개발 빌드에서 assert한다. Tab 순서는 화면 위치가 아니라 머리글·몸통·바닥 행 순서, 행 안에서는 시작에서 끝이라 고정 머리글과 스크롤 위치에 흔들리지 않는다. `rowSpan`은 그 행이 속한 구역(header, body, footer) 안에서 끝난다. `TableRow`에 `key`를 주면 행이 빠지거나 옮겨져도 칸 안의 상태가 그 행을 따라간다. `aria-selected` 행은 `TableRow(selected:)`, `aria-current` 행(오늘, 다음 차례)은 `TableRow(current:)`다. 둘 다 primary soft로 칠하고, Flutter 시맨틱스에는 'current' 표시가 없어 `current`는 '선택됨'으로 읽히지 않는다. ghost의 머리글은 React가 밑에 깔린 면의 색(`--ids-bg-current`)을 쓰지만 Flutter에는 그 값이 없어 `bgBase`로 칠한다.
- **Accordion.** `Accordion(value:)`와 `Accordion.multiple(values:)` 두 생성자다. 닫힌 내용은 상태를 둔 채 숨긴다. outline 제목의 hover 밑줄은 React의 `underline-offset-4`처럼 글자에서 떨어뜨려 직접 긋는다(Flutter `TextStyle`에는 밑줄 위치가 없다). 제목이 `Text('…')` 하나일 때만 그렇고, `Text.rich`나 다른 위젯이 섞인 제목은 기본 밑줄이다. 배치를 한 번 더 하지 않으려고 Flutter가 이미 배치한 글자 조각의 위치를 읽기 때문에, 한 제목 안에서 대체 글꼴로 그려지는 글자(이모지, 한자 등) 아래는 밑줄이 1~3px 어긋날 수 있고, 줄 끝 공백이나 말줄임 뒤까지 조금 더 길게 그어진다. React의 `Accordion.Indicator`는 `AccordionTrigger(indicatorBuilder:)`가 맡는다. 열림 여부만 받고, React처럼 열리면 180도 돌며 스크린 리더에는 읽히지 않는다. React가 Trigger 안의 순서로 정하는 위치는 `indicatorPlacement`(`start`, 기본 `end`)다. `Accordion.Header asChild`로 바꾸던 머리글 단계는 `AccordionTrigger(headingLevel:)`(기본 3, `CardTitle`과 같다)다. 웹에서는 Flutter 엔진이 노드 하나에 역할 하나만 주고 머리글을 버튼보다 먼저 고르므로, trigger를 React의 `<h3><button aria-expanded>`처럼 머리글 노드 안의 버튼 노드로 나눈다. iOS와 Android는 header trait이 나뉜 구조의 어디에 남는지 기기로 확인하지 않았으므로 지금처럼 노드 하나에 버튼과 머리글을 함께 둔다. 열린 내용은 제목이 `Text('…')`일 때 그 제목을 이름으로 하는 region이다. `Text.rich`나 위젯이 섞인 제목은 이름으로 쓸 문자열이 없어 region을 만들지 않는다. 닫히기 시작하면 내용은 region까지 바로 시맨틱스에서 빠진다(React의 `inert`).
- **`Group`** 은 내부 전용이다. React처럼 export하지 않고 `ButtonGroup`·`ToggleGroup`이 공유한다.
- **`Text`** 가 없는 동안 텍스트는 `IdsProvider.of(context).textStyle(IdsTypography.bodyB3Medium, color: ...)`를 `DefaultTextStyle`로 쓴다. 이름은 CSS의 `text-body-b3-medium`과 같다.

## widgetbook

- usecase는 [CLAUDE.md](CLAUDE.md)의 Widgetbook 규칙을 따르고, 스토리 이름·순서·문구는 Storybook(React `index.stories.tsx`)과 같게 한다.
- 링크는 `onPressed`로 옮긴다. `asChild`처럼 Flutter에 없는 동작만 보여 주는 스토리는 뺀다.
- Flutter에 아직 없는 IDS 컴포넌트는 `example/lib/catalog/stand_ins.dart`의 `StandIn*`(Material 위젯)으로 대신한다. usecase 파일은 Material 컨트롤을 직접 쓰지 않는다.
- 그 컴포넌트를 옮기는 PR에서 `StandIn*`을 지우고 usecase를 IDS 컴포넌트로 바꾼다.
- `StandIn*`이 없는 컴포넌트가 필요한 스토리와 Gallery 칸은 빼 두고, 그 컴포넌트를 옮길 때 채운다.

## 분류

컴포넌트 이름과 분류는 React 폴더([CLAUDE.md](../../CLAUDE.md))를 따른다.

**FE 구현, Flutter 미구현.** 옮긴다.

| 분류       | 컴포넌트                                                                                                                                                                                                                                                          |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| action     | `Button` `IconButton` `ButtonGroup` `Toggle` `IconToggle` `ToggleGroup` `FloatingButton`                                                                                                                                                                          |
| form       | `Input` `TextField` `TextArea` `NumberField` `PasswordField` `TelField` `OTPField` `ChipField` `FileField` `ColorField` `Select` `Checkbox` `CheckboxGroup` `Switch` `DateField` `TimeField` `DateTimeField` `PromptInput` |
| data       | `Calendar` `Carousel` `Chip` `ColorPicker` `DataTable` `Image` `Marquee` `QRCode` `TimePicker` `Bubble` `Chart` `CodeBlock`                                                                                                                   |
| feedback   | `Alert` `Toast` `Marker`                                                                                                                                                                                                                               |
| layout     | `Resizable` `Splitter` `MessageScroller`                                                                                                                                                                                                             |
| navigation | `Breadcrumb` `Pagination` `Stepper` `Tabs` `Sidebar`                                                                                                                                                                                                              |
| overlay    | `Dialog` `Drawer` `Menu` `Popover` `Tooltip`                                                                                                                                                                                                                      |
| typography | `Kbd` `Highlight` `Link`                                                                                                                                                                                                                                          |

**FE 미구현.** FE가 만든 뒤 옮긴다: `Text` `Heading` `HStack` `VStack`. `HStack`·`VStack`의 enum은 `lib/src/layout/ids_axis.dart`에 있다.

**예외.**

- `Spacer`는 Flutter SDK 위젯을 re-export한다.
- `Slot`은 만들지 않는다. `asChild`는 조합으로 대신한다.
- `BottomNavigation`은 Flutter 단독이다. 이전 코드(`currentIndex` `onTap`, item은 `icon` `label`)가 출발점이다.

**선행 컴포넌트를 기다리는 기능.** 선행 컴포넌트를 만들 때 함께 추가한다.

- `Tooltip`: `AvatarGroup`의 `+N`에 마우스를 올리면 숨은 사람들의 이름을 보여 준다 (React `AvatarGroup.Overflow`의 `title`).
- `Field`의 라벨을 컨트롤 이름으로: `FieldLabel`은 위젯이라 Field가 그 글자를 컨트롤의 스크린 리더 이름으로 내려 주지 못한다. 지금은 RadioGroup, Slider, Rating이 `semanticLabel`을 따로 받는다. Field가 라벨 문자열을 내려 주게 되면 이 셋은 `semanticLabel`이 없을 때 그 값을 이름으로 쓴다.

**필요해지면 더하는 공개 API.**

- ScrollArea 모서리 값을 앱이 직접 알려 주는 위젯. 지금은 IDS의 둥근 컨테이너(Table 테두리)가 모서리 반지름을 보이지 않는 scope로 내려 주고 ScrollArea가 읽어서, 막대 끝을 곡선 안쪽으로 물린다. 앱이 직접 만든 둥근 상자 안에서는 기본 간격(2px)으로 붙는다. React에서 앱이 `className="rounded-[inherit]"`로 하던 일이고, 필요해지면 그 내부 scope를 공개 위젯(예: `ScrollAreaCorners(radius:, child:)`)으로 열면 된다. 기존 코드는 바뀌지 않는다.

## 색 역할 이름 변경

React와 같은 문법으로 바뀌었다. 배경은 쓰임새(`bgBase`, `bgSurface`, `bgBlock`, `bgXSoft`, `bgXSolid`), 선과 글자는 세기(`borderX`, `borderXStrong`, `textX`, `textXStrong`), 배경 위 글자는 `textOn{배경}`이다. `IdsColors` 필드는 `lib/tokens/ids_color_roles.dart`가 `packages/core/config/color-roles.json`에서 만든다.

| 예전 | 지금 |
| --- | --- |
| `colors.surface` | `colors.bgBase` |
| `colors.onSurface` | `colors.textNeutralStrong` |
| `bgX` / `textOnX` (`bgPrimary` …) | `bgXSolid` / `textOnXSolid` |
| `bgXSubtle` / `textOnXSubtle` | `bgXSoft` / `textOnXSoft` |
| `bgXSubtler` | 없음. `bgXSoft` |
| `bgNeutralSubtlest` / `textOnNeutralSubtlest` | `bgBase` / `textOnBase` |
| `bgNeutralSubtler`, `IdsComponentColors.bgBand` | `bgBlock` |
| `IdsComponentColors.bgPanel`, `IdsComponentShadows.shadowPanel` | `bgSurface`, `shadowSurface` |
| `bgNeutralBold` / `textOnNeutralBold` | `bgNeutralSolid` / `textOnNeutralSolid` |
| `textNeutralBold` | `textNeutralStrong` |
| 색 선 `borderX` (브랜드, 상태) | `borderXStrong`. `borderX` 는 옅은 선 |
| `bgXHover`, `bgXActive`, `bgXSoftHover`, `bgXSoftActive` | 없음. `IdsStateOpacity`로 state layer |
| `IdsColorRoles.baseSlots` | 없음. `IdsColorRoles.neutralOnlySlots` |
| 50~950 `IdsPalette` | `IdsRamp`. `IdsPalette(light:, dark:)` 는 모드마다 9색 |

새로 생긴 것:

- 모든 계열: `textXStrong`, `borderXStrong`
- neutral만: `bgBase`, `bgSurface`, `bgBlock`과 `textOnBase`, `textOnSurface`, `textOnBlock`
- `IdsStateOpacity.hover`·`.press` (0.06 / 0.1), `.tintHover`·`.tintPress` (0.08 / 0.12), `.fillHover`·`.fillPress` (0.1 / 0.18), `IdsStateLayer.fillColor`
- `IdsColorRoles.slotsOf(family)`: neutral 이 아니면 `neutralOnlySlots`를 뺀다

## 옮겨야 할 규약

### `useInteractive` → `Interactive`

```text
{ hovered, active, focused, focusVisible, pressed, disabled }
```

- `active`(누르는 중)와 `pressed`(외부 주입, Toggle의 on)는 별개
- `focused`에는 시각 효과가 없다. 포커스 링은 `focusVisible`에만
- hover는 마우스일 때만
- Enter / Space로도 `active`
- 누름이 취소되면(`onTapCancel`) `active`만 되돌린다. 누름이 드래그로 바뀔 때도 불리고 그때 마우스는 아직 위에 있으므로, `hovered`는 `MouseRegion`의 enter·exit만 바꾼다
- `disabled`가 되면 `hovered`, `active`를 버린다. 비활성 요소에는 pointer leave·up이 오지 않는다
- 스타일 적용은 `pressed > active > hovered` 우선순위로 하나만. state 객체는 원시값 그대로
- `onInteractionChange`로 부모에 미러링. controlled 아님
- `Interactive` 안의 `Interactive`를 누르면 바깥은 포커스를 가져가지 않고 `onPressed`도 부르지 않는다. 안쪽이 `disabled`여도 같다 (React `isFromNestedControl`)
- 포인터로는 누름이 확정된 뒤(`onTap`)에 포커스를 가져간다. React는 pointer down에 가져가지만, Flutter의 tap down은 누가 눌릴지 정해지기 전에 온다. 그래서 안쪽 컨트롤(`TextField`, Material 버튼 포함)을 누르거나 스크롤로 바뀐 누름은 바깥의 포커스를 옮기지 않는다
- 키로 생긴 `active`는 primary focus를 잃으면 버린다. 포커스가 자식으로 내려가도 같다
- `T | (state) => T`: `Button` `IconButton` `Toggle` `IconToggle` `FloatingButton`의 prop 대부분(`children` `variant` `size` `colorScheme` …). 이벤트 핸들러, `disabled`, `pressed`, `value`는 제외

| React                             | Flutter                                       |
| --------------------------------- | --------------------------------------------- |
| `onPointerEnter/Leave`            | `MouseRegion`                                 |
| `onPointerDown/Up/Cancel`         | `Listener` 또는 `GestureDetector`             |
| `onFocus/Blur` + `:focus-visible` | `Focus` + 포커스 원인 추적 (아래 참고)        |
| `onKeyDown` Enter/Space           | `Focus.onKeyEvent` 또는 `Shortcuts`/`Actions` |
| `T \| (state) => T`               | `ValueBuilder<InteractiveState>` 계열         |

**`focusVisible`.** `Interactive`가 포커스 원인을 직접 추적한다. 포커스를 얻는 시점에 한 번 계산하고, blur에서 `false`로 되돌린다. `FocusManager.instance.highlightMode`는 전역 입력 모드라서 그것만으로는 마우스 클릭에도 링이 뜬다.

```text
focusVisible = focused
            && 자기 자신의 탭으로 얻은 포커스가 아님
            && highlightMode == FocusHighlightMode.traditional
```

| 포커스 원인                                  | `focusVisible` |
| -------------------------------------------- | -------------- |
| Tab / 방향키 이동                            | `true`         |
| 마우스 클릭                                  | `false`        |
| 터치 탭                                      | `false`        |
| `requestFocus()` — 직전 입력이 키보드·마우스 | `true`         |
| `requestFocus()` — 직전 입력이 터치          | `false`        |

위 표가 `Interactive` 위젯 테스트의 계약이다.

**`Button`을 옮길 때 정한다.** 지금은 다루지 않는다.

- 자리는 지키고 동작만 끄는 모드. 지금 `PressableSurface`(Card, Item)는 `onPressed`가 없으면 `Interactive`를 빼고 그려서, `onPressed`가 null과 함수 사이로 바뀌면 안쪽 State가 초기화된다
- 스크롤 안에서 짧게 탭해도 `active`가 보이는 최소 유지 시간
- 누르는 중에 안쪽 `Interactive`가 사라지면 바깥이 눌린다
- `focusNode`를 바꾸면 이전 노드의 링이 남는다
- `select`·`gameButtonA` 키 (TV, 게임패드)

### control surface — Button / IconButton / Toggle / IconToggle 공통

[control-surface.ts](../react/src/internal/surfaces/control-surface.ts) 그대로. `colorScheme`이 계열 하나(X)를 고르고 variant가 그 계열의 역할을 쓴다. 역할은 `IdsProvider.of(context).colors`의 필드다(`bgPrimarySoft`, `textOnPrimarySolid` …). 치수는 `Button` 때 Figma로 덮어쓴다.

| `colorScheme`                       | fill / on-fill                          | soft / on-soft                        | quiet               | ring                  |
| ----------------------------------- | --------------------------------------- | ------------------------------------- | ------------------- | --------------------- |
| `primary` `secondary` `tertiary`    | `bgXSolid` / `textOnXSolid`             | `bgXSoft` / `textOnXSoft`             | `textNeutralStrong` | `borderXStrong`       |
| `neutral`                           | `bgNeutralSolid` / `textOnNeutralSolid` | `bgNeutralSoft` / `textOnNeutralSoft` | `textNeutralStrong` | `borderNeutralStrong` |
| `danger` `success` `warning` `info` | `bgXSolid` / `textOnXSolid`             | `bgXSoft` / `textOnXSoft`             | `textX`             | `borderXStrong`       |

|           | 배경 default                              | hover / active                                   | 전경    | 테두리·그림자                                                  |
| --------- | ----------------------------------------- | ------------------------------------------------ | ------- | -------------------------------------------------------------- |
| `solid`   | fill                                      | 검정 층 `fillHover` / `fillPress` (0.1 / 0.18)    | on-fill | 그림자 `shadow-xs`                                             |
| `soft`    | soft                                      | 색 계열은 fill 층 0.08 / 0.12, neutral 은 0.06 / 0.1 | on-soft | 없음                                                           |
| `outline` | `IdsComponentColors.bgControlOutline`     | 상태 계열은 fill 층 0.08 / 0.12, 그 밖은 0.06 / 0.1 | quiet   | 안쪽 1px `IdsComponentColors.borderControlOutline`, `shadow-xs` |
| `ghost`   | 투명                                      | outline 과 같다                                  | quiet   | 없음                                                           |

- state layer: 배경 위에 전경색을 `IdsStateOpacity.hover`·`.press` 알파로 한 겹 더 칠한다(`Color.lerp(background, foreground, IdsStateOpacity.hover)`, `theme_roles.dart` 의 `withStateLayer`와 같은 계산). 어두운 글자 아래에서는 어두워지고 밝은 글자 아래에서는 밝아진다. 테마가 이 두 층 아래의 글자 대비까지 지키도록 역할을 고른다(`theme_roles.dart`)
- 테마 색은 `solid`·`soft`만 쓴다. `outline`·`ghost`는 중립(`quiet`)이다
- `outline` 테두리는 `colors.borderNeutral`이다. `DecoratedBox` + `Border.all(width: 1)` (기본 `strokeAlignInside`, 높이 불변) + 안쪽 `Padding`. `Container(decoration:)`는 자식을 1px inset하므로 쓰지 않는다
- 브랜드 fill을 `withValues(alpha: 0.9)`로 흐리게 하지 않는다. hover·press는 state layer다
- `glossy`는 state layer 대신 광택 그라디언트를 옮긴다(React에서 `state-layer`가 `background-image`를 차지하기 때문)
- Toggle·IconToggle은 크기와 `colorScheme`은 같고 variant만 [toggle-surface.ts](../react/src/internal/surfaces/toggle-surface.ts)를 따른다. 꺼져 있으면 모두 투명(`outline`만 테두리)이고 hover·active는 state layer 0.06 / 0.1 이다. 켜지면(`pressed`) `ghost`·`outline`은 press 층(0.1)만 남기고 글자는 quiet 그대로, `soft`·`solid`·`glossy`는 그 variant의 채움과 전경을 쓴다
- `focusVisible`: 바깥 3px 링(ring 색 40%)과 안쪽 1px 테두리를 ring 색으로
- 전환은 색·배경·테두리·그림자·state layer 알파, 시간은 `IdsMotion.fast`. reduced motion이면 전환 없음
- Semantics는 컴포넌트가 주입한다 (button, label, enabled. Toggle은 `toggled`)
- 크기 (radius는 모두 `radius.standard`):

|            | 높이 | 좌우 | 아이콘 쪽 | 간격 | 아이콘 | 글자                   |
| ---------- | ---- | ---- | --------- | ---- | ------ | ---------------------- |
| `standard` | 36   | 16   | 12        | 8    | 16     | `bodyB3Medium` (14)    |
| `tiny`     | 32   | 12   | 10        | 6    | 14     | `captionC1Medium` (12) |

### 그룹 전파

그룹은 `orientation`, `size`, `variant`를 내려준다. 자식은 자기 값이 있으면 그것을 쓰고, 없으면 그룹 값을 쓴다(`size ?? group.size ?? standard`, `variant ?? group.variant ?? solid`). 어긋나도 throw하지 않는다. 그룹 안의 그룹은 바깥 그룹 값을 물려받는다. [group](../react/src/components/utility/group/root.tsx) 참고.

- 컨트롤은 `Group.maybeOf(context)`로 그룹 값(`GroupData`: `orientation`, `attached`, `size`)을 읽는다
- `attached: false`인 그룹의 `GroupSeparator`는 컨트롤 가운데에 서는 짧은 선이다. standard 20, tiny 16. 8px 간격이 이미 떼어 놓으므로 여백은 없다
- 떨어진 `ToggleGroup`은 토글을 늘이지 않는다. 늘이는 건 `attached`일 때뿐이다(React `flex-1`). `ToggleGroup`을 만들 때 따른다
