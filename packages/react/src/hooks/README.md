# hooks

여러 컴포넌트가 함께 쓰는 hook 입니다.

- `use-interactive.ts` 의 hook, 함수, 상수, 타입과 `useControllableState` 는 `src/index.ts` 가 내보내는 공개 API 입니다. 이름이나 시그니처를 바꾸면 breaking change 입니다.
- 이름이 `useInternal` 로 시작하는 hook 은 내보내지 않습니다.

| 파일                                                     | 내용                                                 | 쓰는 곳                                                              |
| -------------------------------------------------------- | ---------------------------------------------------- | -------------------------------------------------------------------- |
| [`use-clipboard-support.ts`](#use-clipboard-supportts)   | `navigator.clipboard.writeText` 가 있는지            | ColorPicker, CodeBlock 과 Message 의 복사 버튼                      |
| [`use-controllable-state.ts`](#use-controllable-statets) | 제어와 비제어를 한 모양으로 다루는 state             | 값이나 열림 상태를 가진 컴포넌트 대부분                              |
| [`use-form-reset.ts`](#use-form-resetts)                 | native 폼 reset 뒤에 컴포넌트 state 를 되돌리는 hook | 자기 state 를 가진 폼 컨트롤                                         |
| [`use-media-query.ts`](#use-media-queryts)               | media query 가 맞는지                                | 동작 줄이기, IdsProvider 의 `system` 모드, 좁은 화면의 drawer        |
| [`use-interactive.ts`](#use-interactivets)               | hover, press, focus 상태와 그 `data-*` 속성          | Button 계열, Checkbox, Radio, Chip, Accordion, `internal/hooks/use-surface.ts` |
| [`use-reduced-motion.ts`](#use-reduced-motionts)         | 동작 줄이기 설정(`prefers-reduced-motion`)           | Marquee, Carousel(`internal/slides`)                                 |
| [`use-resize-observer.ts`](#use-resize-observerts)       | 요소 크기가 바뀔 때마다 부르는 callback              | Chart, Scheduler, Toaster, Editor 의 끌기 손잡이                     |

## use-clipboard-support.ts

이 페이지에서 `navigator.clipboard.writeText` 를 쓸 수 있는지 알려 주는 hook 입니다. 복사 버튼은 이 값이 `false` 면 그리지 않습니다. CodeBlock 은 버튼 대신 언어 이름을 글자로 둡니다.

### 쓰는 곳

- ColorPicker.Copy, CodeBlock.Copy

### 쓰는 법

```ts
// components/data/code-block/parts/copy.tsx
const supported = useInternalClipboardSupport();
if (!supported) return <span className={styles.copy()}>{language}</span>;
```

### 왜 이렇게

- Clipboard API 는 보안 컨텍스트(https, localhost)에만 있습니다. http 로 연 페이지에서 누를 수 없는 버튼을 그리지 않습니다.
- 서버와 hydration 의 첫 렌더는 `false` 입니다. 서버는 브라우저를 모르고, hydration 은 서버 HTML 과 같아야 합니다. 버튼은 hydration 바로 뒤의 렌더에서 나타납니다.
- 값은 페이지가 사는 동안 바뀌지 않아서 아무것도 구독하지 않습니다.
- ColorPicker 의 `use-color-picker.ts` 에 있던 것을 CodeBlock 이 함께 쓰려고 옮겼습니다. 거기서 가져오면 CodeBlock 이 색 계산 모듈까지 끌고 옵니다.

### 알아둘 것

- 버튼이 hydration 뒤에 생기므로, 자리를 차지하는 곳에 두면 레이아웃이 밀립니다. CodeBlock 은 절대 위치에 두고, 버튼이 되기 전에는 같은 자리에 언어 이름을 글자로 둡니다.

## use-controllable-state.ts

`value` 가 있으면 제어, 없으면 비제어로 동작하는 state 입니다. `[current, setValue]` 를 돌려줍니다.

### 쓰는 곳

- Toggle, ToggleGroup, Accordion, Alert, Calendar, Chip, ColorPicker, TimePicker, Checkbox, CheckboxGroup, ChipField, ColorField, FileField, NumberField, PasswordField, Radio, RadioGroup, Rating, Select, Slider, [`internal/temporal-field`](../internal/temporal-field/README.md), Carousel(자동 넘김, [`internal/slides`](../internal/README.md#slides) 의 자리)

### 쓰는 법

```ts
// components/form/radio-group/hooks/use-radio-group.ts
const [value, setValue] = useControllableState<T | null>({
  value: valueProp,
  defaultValue,
  onValueChange: onValueChange as ((next: T | null) => void) | undefined,
});
const controlled = valueProp !== undefined;

useInternalFormReset(rootRef, () => {
  if (!controlled) setValue(defaultValue, { silent: true });   // reset 은 편집이 아니다
});
```

### 왜 이렇게

- `value !== undefined` 면 제어입니다. `null` 은 제어된 빈 값입니다(RadioGroup, TimeField 의 빈 값).
- 제어일 때 `setValue` 는 `onValueChange` 만 부릅니다. 화면은 부모가 `value` 를 바꿔야 바뀝니다.
- 새 값이 지금 값과 같으면(`isEqual`, 깊은 비교) 아무것도 하지 않습니다(`sameEvenIfRebuilt`). Slider 와 그룹은 움직이거나 누를 때마다 배열이나 Set 을 새로 만드므로, 참조만 비교하면 바뀌지 않은 값도 바뀌었다고 알립니다.
- 비교하는 "지금 값" 은 렌더된 `current` 가 아니라, 다음 렌더 전에 이미 알린 값이 있으면 그 값입니다(`reportedBeforeRender`). 한 편집이 두 길로 들어올 때 값을 두 번 알리지 않기 위해서입니다. Firefox 는 IME 로 친 글자를 compositionend 와 input 에서 차례로 알리고, NumberField 는 두 곳에서 모두 값을 정합니다. 렌더가 끝나거나(layout effect) 지금 하던 일(task)이 끝나면 이 기록을 지웁니다. 같은 입력이 한 task 안에서 두 번 들어온 것만 한 번으로 칩니다. 제어 컴포넌트의 부모가 값을 받아들이지 않아 렌더가 없어도, 다음 편집은 다시 알립니다(Select 의 바깥 누르기 뒤 Tab).
- `{ silent: true }` 는 값만 바꾸고 `onValueChange` 를 부르지 않습니다. native 폼 reset 은 change 이벤트 없이 값을 되돌리므로, 기본값을 되돌리는 컴포넌트가 일어나지 않은 편집을 알리지 않게 합니다.

### 알아둘 것

- `setValue` 는 렌더가 바뀌어도 같은 함수입니다. React 의 `setState` 처럼 effect 의 의존성이나 context 값에 넣어도 다시 실행되지 않습니다. 렌더한 값과 callback 은 `useInsertionEffect` 에서 ref 에 옮겨 둡니다. 자식의 layout effect 가 부르더라도 이번 렌더의 값을 보게 하려는 것입니다.
- updater 함수(`setValue((prev) => ...)`)는 React 의 state 큐가 아니라 이번 렌더 뒤에 알린 마지막 값(없으면 `current`)으로 계산됩니다. 한 이벤트에서 두 번 부르면 두 번째는 첫 번째 결과를 봅니다(`tests/use-controllable-state.test.tsx`).
- 비제어일 때 `defaultValue` 는 첫 렌더에서만 읽습니다. 나중에 바뀐 `defaultValue` 는 reset 핸들러가 직접 넘길 때만 반영됩니다.
- 폼 reset 으로 값을 되돌리는 컴포넌트는 모두 `silent` 로 부릅니다(Select 와 ChipField 포함). `tests/select.test.tsx` 와 `tests/chip-field.test.tsx` 가 reset 이 값을 알리지 않는지 확인합니다.

## use-form-reset.ts

`<form>` 의 native reset 뒤에 컴포넌트가 자기 state 를 기본값으로 되돌리게 하는 hook 입니다.

### 쓰는 곳

- Checkbox, CheckboxGroup, ChipField, ColorField, FileField, NumberField, OTPField, Radio, RadioGroup, Rating, Select, Slider, TelField, ToggleGroup, [`internal/temporal-field`](../internal/temporal-field/README.md)
- PasswordField 와 Field 는 `reset` 리스너를 따로 둡니다. text-control 의 `useInternalInputValue` 도 `reset` 을 직접 듣습니다.

### 쓰는 법

```ts
// internal/temporal-field/hooks/use-temporal-field.ts
useInternalFormReset(controlRef, () => {
  setValue(options.defaultValue, { silent: true });
  dropDraft();
  setOpen(false);
});
```

### 왜 이렇게

- native reset 은 각 컨트롤의 DOM 값을 되돌리지만, 자기 state 를 가진 컴포넌트는 옛 값을 다시 렌더합니다. 그래서 reset 을 듣고 state 를 되돌립니다.
- 폼은 `ownerForm` 으로 찾습니다. `form` 속성이 있는 요소(input, select, textarea, button)는 `element.form` 을, 폼 요소가 아닌 것(Slider 나 RadioGroup 의 `div` 루트)은 가장 가까운 `<form>` 을 씁니다.
- 핸들러는 리스너 안에서 바로 돌지 않고 `setTimeout` 으로 한 task 미룹니다(`afterBrowserRestoresValues`). 그때는 브라우저가 컨트롤 값을 되돌렸고 뒤에 등록된 리스너도 모두 돌았으므로, `event.defaultPrevented` 로 취소된 reset 을 건너뜁니다.
- 최신 `onReset` 은 ref 에 두므로 리스너는 다시 붙지 않습니다.

### 알아둘 것

- microtask 로는 부족합니다. 사용자가 직접 누른 `<button type="reset">` 에서 Chromium 은 리스너가 끝나자마자 microtask 를 돌리는데, 그때는 컨트롤 값을 되돌리기 전이고 뒤의 리스너가 아직 `preventDefault()` 를 부르지 않았습니다. 스크립트의 `form.reset()` 에서는 microtask 도 복원 뒤에 돌아서 차이가 보이지 않습니다. 그래서 테스트는 진짜 reset 버튼을 누릅니다.
- 되돌릴 값은 보통 prop(`defaultValue` 등)에서 가져옵니다. 비제어 Radio 는 브라우저가 되돌린 `input.checked` 를 읽고(`restoredByBrowser`), React 의 value tracker 에도 그 값을 알립니다(`letReactSeeRestoredValue`).
- `div` 루트는 가장 가까운 `<form>` 조상으로 찾으므로, `form="id"` 속성으로 바깥 폼에 묶인 그룹은 그 폼의 reset 을 듣지 못합니다.

## use-interactive.ts

컴포넌트가 hover, press, focus 상태를 스스로 갖게 하는 hook 과 그 헬퍼입니다. 상태를 보여 주는 규칙은 [InteractiveState](../foundations/interactive-state/README.md) 에 있습니다.

### 쓰는 곳

| 이름                                        | 쓰는 곳                                                                                                        |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `useInteractiveProps`                       | Button 의 `use-button.ts`. Button, IconButton, Toggle, IconToggle, FloatingButton 이 이 hook 을 거친다         |
| `useInteractive`                            | Checkbox, Radio, Chip, Accordion.Trigger, [`internal/hooks/use-surface.ts`](../internal/README.md#hooksuse-surfacets)(Card, Item) |
| `interactiveDataProps`                      | Chip, Accordion.Trigger, `internal/hooks/use-surface.ts`, `useInteractiveProps`                                          |
| `WithInteractiveValues`, `InteractiveState` | Button, IconButton, Toggle, IconToggle, FloatingButton 의 Props                                                |
| `INTERACTIVE_STATE_DEFAULTS`                | InteractiveState foundation 스토리                                                                             |

### 쓰는 법

```tsx
// components/action/button/hooks/use-button.ts: prop 을 풀고, 핸들러와 data-* 를 한 번에 받는다
const { state, handlers, dataProps, props: resolved } = useInteractiveProps<HTMLElement, P>(props);

// components/data/accordion/parts/trigger.tsx: 상태만 필요하면 useInteractive
const { state: interaction, handlers } = useInteractive<HTMLButtonElement>({
  disabled: item.state.disabled,
  onKeyDown: (event) => {
    onKeyDown?.(event);
    if (!event.defaultPrevented) root.onTriggerKeyDown(event);
  },
  onKeyUp,
  onFocus,
  onBlur,
  // ...
});

<button {...handlers} {...interactiveDataProps(interaction)} /* ... */ />
```

### 왜 이렇게

- 상태의 주인은 컴포넌트입니다. `onInteractionChange` 는 부모에게 상태의 사본을 알리는 콜백이고, 제어 prop 이 아닙니다.
- hover 는 `pointerType === 'mouse'` 일 때만 켭니다. 터치에서는 켜지지 않습니다.
- `focusVisible` 은 focus 때 요소가 `:focus-visible` 인지 읽어 정합니다. Enter 와 Space 의 keydown 은 active 를 켜고 keyup 은 끕니다.
- 누르는 도중이나 pointer 아래에서 disabled 가 된 컨트롤은 pointerleave, pointerup 을 받지 못합니다(native disabled button 은 pointer 이벤트를 아예 받지 않습니다). 그대로 두면 반응하지 않는 컨트롤에 hover 층(`state-hover`)이 남으므로, `disabled` 가 켜지는 렌더에서 바로 끕니다(`disabledBefore`, `stuckWithoutPointerEvents`).
- native `:disabled` 인 요소에서 온 blur, keyup, pointerup, pointerleave, pointercancel 은 state 를 `startTransition` 안에서 바꿉니다(`deferPastFormActionWhenDisabled`).
  - `useFormStatus` 의 `pending` 으로 `disabled` 가 된 submit 버튼이 이 경로를 탑니다. 마우스로 누르면 브라우저가 버튼을 blur 합니다. Chromium 은 disabled 를 거는 commit 안에서, Linux 의 Firefox 는 몇 ms 뒤에 blur 를 보냅니다. Enter 로 누르면 disabled 가 된 버튼이 Enter 의 keyup 을 받습니다.
  - React 19.2 에서는 action 이 도는 동안 form 안의 컴포넌트가 다시 렌더하면 form 이 bailout 하면서 `HostTransitionContext` 값을 채우지 않습니다. 그러면 `useFormStatus` 가 `pending: false` 를 읽고 버튼이 다시 켜집니다. React 19.3 은 bailout 에서도 값을 채웁니다.
  - transition 은 진행 중인 async action 이 끝날 때까지 기다렸다가 action 의 결과와 함께 렌더합니다. action 밖에서는 곧바로 렌더하므로 hover 와 focus 상태가 늦게 지워지지 않습니다.
  - action 이 끝날 때까지 `focusVisible` 이 남으므로, CSS 패키지의 `focus-ring` 은 `:disabled` 요소의 `[data-focus-visible]` 에 ring 을 그리지 않습니다(`packages/core/config/css.json` 의 `focusRing.triggers`, `data-focus-visible` 의 `unlessPseudo: "disabled"`). native disabled 요소에 실제 포커스가 있으면 `:focus-visible` 이 ring 을 그립니다.
  - `tests/compat-form-actions.test.tsx` 의 natively disabled Button 테스트 두 개가 이것을 확인합니다. 하나는 브라우저가 blur 한 뒤에, 다른 하나는 Enter 로 제출하고 포커스를 옮긴 뒤에 `pending` 과 ring 을 단언합니다.
- `interactiveDataProps` 는 DOM 에 pressed, active, hovered 중 하나만 이 순서의 우선순위로 붙입니다(`pressedOverActiveOverHovered`). 같은 속성(state 층의 불투명도, 배경 등)을 두고 클래스끼리 다투지 않게 하기 위해서입니다. render prop 이 받는 `state` 는 원래 값을 그대로 둡니다.
- `WithInteractiveValues<P>` 는 prop 을 `T | ((state) => T)` 로 넓힙니다. 이벤트 핸들러, 이미 함수인 prop, `ref`, `disabled`, `key`, `formAction`, `pressed`, `defaultPressed`, `onPressedChange`, `value` 는 넓히지 않습니다.
- `resolveInteractiveProps` 는 함수인 prop 을 state 로 풉니다. `CALLBACK_PROPS`(`on*`, `formAction`, `ref`)는 state 를 받는 함수가 아니라 콜백이므로 그대로 둡니다.
- `useInteractiveProps` 는 props 에서 옵션을 골라 `useInteractive` 에 넘기고, 나머지를 풀고, 핸들러 키(`INTERACTIVE_HANDLER_KEYS`)와 DOM 에 없는 키(`pressed`, `defaultPressed`, `onPressedChange`, `onInteractionChange`)를 뺍니다.

### 알아둘 것

- 돌려받은 `handlers` 를 요소에 펼칩니다. `useInteractiveProps` 의 `props` 에는 핸들러 키가 빠져 있어서 `props` 만 펼치면 상태가 바뀌지 않습니다. 앱이 넘긴 핸들러는 `handlers` 안에서 불립니다.
- 함수 자체를 값으로 받는 prop 을 새로 만들면 `CALLBACK_PROPS` 에 더합니다. 아니면 렌더 중에 state 를 인자로 불립니다.
- `onInteractionChange` 는 마운트할 때도 한 번 불립니다.
- DOM 속성 이름은 키를 kebab-case 로 바꾼 것입니다(`focusVisible` 은 `data-focus-visible`). CSS 패키지의 `focus-ring` 이 `[data-focus-visible]` 을 읽습니다.

## use-reduced-motion.ts

사용자가 운영체제에서 동작 줄이기를 켰는지(`(prefers-reduced-motion: reduce)`) 알려 주는 hook 입니다. 설정이 바뀌면 다시 렌더합니다.

### 쓰는 곳

- Marquee: 동작 줄이기면 복제본과 멈춤 버튼을 그리지 않고, 흐르지 않는 상태(`data-paused`)로 둡니다.
- Carousel: [`internal/slides`](../internal/README.md#slides) 가 버튼, 점, 키로 넘길 때 움직임 없이 바로 옮기고(`jump`), 자동 넘김을 멈춘 채 시작합니다.

### 쓰는 법

```ts
// components/data/marquee/root.tsx
const reduced = useInternalReducedMotion();
const pause = reduced ? undefined : nodes.filter(isPause).at(-1);
```

### 왜 이렇게

- `useSyncExternalStore` 로 `matchMedia` 의 `change` 를 구독합니다. 설정을 켜고 끄면 새로고침 없이 따라갑니다.
- 서버와 hydration 의 첫 렌더는 `false` 입니다(`noPreferenceOnTheServer`). 서버는 설정을 모르고, hydration 은 서버 HTML 과 같은 값으로 해야 불일치가 나지 않습니다. 실제 값은 hydration 바로 뒤의 렌더에서 들어옵니다.
- `matchMedia` 가 없는 환경(Node)에서는 구독하지 않고 `false` 입니다.

### 알아둘 것

- 모양은 이 hook 이 아니라 CSS 의 `motion-reduce:` variant 가 먼저 정합니다. hook 은 hydration 뒤에야 `true` 가 되므로, 서버 HTML 의 첫 그림부터 맞으려면 CSS 가 같은 조건을 맡아야 합니다. hook 은 요소를 그릴지 말지(복제본), 상태가 무엇인지처럼 CSS 가 못 하는 일만 합니다.
- Carousel 은 자동 넘김의 기본값을 `playing` 이 아니라 "고르지 않음(`undefined`)" 으로 두고, 고르지 않은 동안만 이 hook 의 값을 따릅니다. 첫 렌더의 `false` 가 재생 상태로 굳지 않게 하려는 것입니다(`components/data/carousel/hooks/use-carousel-motion.ts`).

## use-media-query.ts

`useInternalMediaQuery(query)` 는 media query 가 맞는지 돌려주고, 바뀌면 다시 렌더합니다.

### 쓰는 곳

- `useInternalReducedMotion`, IdsProvider 의 `system` 모드, [`internal/overlay`](../internal/overlay/README.md) 의 좁은 화면 drawer 판정

### 쓰는 법

```ts
// internal/overlay/hooks/use-drawer-presentation.ts
return useInternalMediaQuery(narrow === 'drawer' ? SMALL_SCREEN : null);
```

### 왜 이렇게

- `useSyncExternalStore` 로 읽어서 tearing 이 없습니다. 서버와 hydration 의 첫 렌더는 `false` 입니다.
- `null` 을 주면 구독하지 않고 `false` 입니다. 쓰지 않는 query 는 `matchMedia` 를 부르지 않습니다.
- `matchMedia` 가 없는 환경에서도 `false` 입니다.

## use-resize-observer.ts

`useInternalResizeObserver(target, onResize)` 는 요소를 붙인 layout effect 에서 `onResize` 를 한 번 부르고, 크기가 바뀔 때마다 다시 부릅니다.

### 쓰는 곳

- Chart 의 크기, Scheduler 의 시간 높이, Toaster 의 toast 높이, Editor 끌기 손잡이의 자리

### 쓰는 법

```ts
// components/data/chart/hooks/use-chart-size.ts
useInternalResizeObserver(ref, (element) => {
  const next = sizeOf(element);
  setSize((current) => (sameSize(current, next) ? current : next));
});
```

### 왜 이렇게

- `target` 은 요소, ref, `null` 을 받습니다. `null` 이면 지켜보지 않습니다. 조건이 있으면 `enabled ? ref : null` 로 줍니다.
- 처음 부르는 것이 layout effect 안이라 첫 paint 전에 크기를 압니다. ResizeObserver 의 첫 알림은 paint 뒤에 옵니다.
- `onResize` 는 `useEffectEvent` 로 읽습니다. callback 이 바뀌어도 observer 를 다시 만들지 않고, 늘 마지막 렌더의 callback 을 부릅니다.

### 알아둘 것

- ref 는 effect 가 실행될 때 읽습니다. ref 가 가리키는 요소가 렌더 뒤에 바뀌면 따라가지 않습니다. 요소가 바뀌는 곳은 ref 대신 state 로 받은 요소를 줍니다.
- 지켜보는 동안 바뀌는 다른 값으로 다시 재야 하면(Marquee 의 방향, TimePicker 의 선택) 이 hook 을 쓰지 않고 effect 를 직접 둡니다.

