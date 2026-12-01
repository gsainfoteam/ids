# internal

여러 컴포넌트가 함께 쓰지만 패키지 밖으로 내보내지 않는 코드입니다.

- `src/index.ts` 가 내보내지 않으므로 이름과 모양을 바꿔도 공개 API 는 그대로입니다. 대신 이 코드를 쓰는 컴포넌트의 동작이 함께 바뀝니다.
- 한 컴포넌트만 쓰는 로직은 여기 두지 않고 그 컴포넌트 폴더의 `use-<component>.ts` 에 둡니다.
- hook 은 [`hooks/`](../hooks/README.md), 범용 함수는 [`utils/`](../utils/README.md) 에 있습니다.

## 모듈 목록

| 모듈                                             | 내용                                                                                  | 쓰는 곳                                                                                                                                                                                                               |
| ------------------------------------------------ | ------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`lib/accessible-name.ts`](#libaccessible-namets)       | 이름이 꼭 필요한 컴포넌트의 `AccessibleName` 타입과 이름 없음 경고                    | Breadcrumb, Calendar, Chart, MessageScroller, OTPField, Pagination, PromptInput, QRCode, Rating, Scheduler, Sidebar, Stepper, Timeline, `temporal-field/` |
| [`parts/arc.tsx`](#partsarctsx)                             | 원호 SVG 와 그 치수                                                                   | Spinner, CircularProgress                                                                                                                                                                                             |
| [`surfaces/lib/control-surface.ts`](#surfaceslibcontrol-surfacets)       | 버튼류 컨트롤의 클래스 조각, scheme 클래스, compound variant                          | Button, IconButton, Toggle, IconToggle, FloatingButton                                                                                                                                                                |
| [`lib/corner-shape.ts`](#libcorner-shapets)           | 요소 모서리의 `corner-shape` 를 초타원 지수로 읽기, 그 모서리로 자르는 `clip-path`  | `resize-handle/`, ScrollArea, Image, Drawer, Badge                                                                                                                                                                                     |
| [`lib/corner-geometry.ts`](#libcorner-geometryts)     | 계산된 모서리 반지름 읽기, 곡선의 45도 지점이 모서리에서 들어온 거리                  | ScrollArea, Badge |
| [`date-locale.ts`](#date-localets)               | BCP 47 locale 풀이, Intl 로 읽는 시간제, 날짜 순서, 월 이름, 주 시작                  | Calendar, TimePicker, DateField, TimeField, DateTimeField, `temporal-field/`                                                                                                                                          |
| [`lib/drag-surface.ts`](#libdrag-surfacets)             | 끌어 옮기는 항목의 놓을 자리 선, 따라오는 복사본, 들어 올린 모양, 끌기를 끝낸 click 과 Space 삼키기 | Sidebar, Editor, Scheduler |
| [`hooks/use-drag-sensors.ts`](#hooksuse-drag-sensorsts)             | 끌기를 시작하는 규칙: 마우스 4px, 터치 250ms 누르기 | Sidebar, Editor, Scheduler |
| [`lib/decimal.ts`](#libdecimalts)                       | step 계산에 쓰는 정확한 십진수(decimal.js)                                            | NumberField, Slider                                                                                                                                                                                                   |
| [`field-popup/`](./field-popup/README.md)        | 필드가 여는 팝업(popover, drawer)과 그 머리, 검색 상자                                | Select, ChipField, ColorField, Menu, `temporal-field/`                                                                                                                                                                |
| [`surfaces/lib/field-surface.ts`](#surfaceslibfield-surfacets)           | 텍스트류 필드와 팝업 trigger 의 상자, 상자 안 버튼의 클래스 조각                      | `text-control/`, `temporal-field/`, Select, ChipField, ColorField, FileField, PasswordField, TextArea                                                                                                                 |
| [`surfaces/lib/footer-band.ts`](#surfaceslibfooter-bandts)             | 카드와 대화상자 바닥의 버튼 띠 클래스 조각                                          | Card, Dialog                                                                                                                                                                                                          |
| [`lib/form-bridge.ts`](#libform-bridgets)               | 폼 라이브러리 bridge 가 Field 의 컨트롤에 값을 잇는 공용 함수                         | `react-hook-form.tsx`, `tanstack-form.tsx`                                                                                                                                                                            |
| [`parts/form-value.tsx`](#partsform-valuetsx)               | native input 이 없는 컨트롤을 FormData 와 제약 검증에 넣는 컴포넌트                   | Select, ChipField, ColorField, FileField, Slider, CheckboxGroup, ToggleGroup, `temporal-field/`                                                                                                                       |
| [`lib/icon-label.ts`](#libicon-labelts)                 | 아이콘 요소에서 이름을 찾는 함수, 이미 이름이 있는지 보는 함수                         | `hooks/use-icon-label.ts`                                                                                                                                                                                |
| [`hooks/use-icon-label.ts`](#hooksuse-icon-labelts)     | 아이콘만 있는 컨트롤의 이름을 아이콘에서 찾는 hook                                    | IconButton, IconToggle, FloatingButton                                                                                                                                                                                |
| [`surfaces/lib/icon-square.ts`](#surfaceslibicon-squarets)               | 아이콘만 있는 정사각형 컨트롤의 크기                                                  | IconButton, IconToggle                                                                                                                                                                                                |
| [`lib/image-status.ts`](#libimage-statusts)             | `<img>` 를 불러오는 상태의 타입, 크기 없는 이미지를 `decode()` 로 가리는 함수            | `hooks/use-image-status.ts`, `hooks/use-image-settled-before-mount.ts`                                                                                                                                                                                                         |
| [`hooks/use-image-status.ts`](#hooksuse-image-statusts) | `<img>` 를 불러오는 상태와 그 상태를 알리는 `report`                                  | Avatar, Image                                                                                                                                                                                                         |
| [`hooks/use-image-settled-before-mount.ts`](#hooksuse-image-settled-before-mountts) | hydration 전에 끝난 이미지 읽기                                            | Avatar, Image                                                                                                                                                                                                         |
| [`lib/keys.ts`](#libkeysts)                             | 위젯 키 조작을 키→동작 표로 읽는 `keyHandler`, 조합 중 입력 판정                      | Accordion, Alert, Button, Chip, ChipField, ColorField, ColorPicker, Image, Menu, NumberField, RadioGroup, Select, Slider, TimePicker, Toaster, Group, `overlay/`, `hooks/use-pressable.ts`, `resize-handle/`, `temporal-field/`, `text-control/`, `zoom-pan/` |
| [`lib/intl-words.ts`](#libintl-wordsts)                 | 문구 대신 Intl 이 만드는 낱말: 상대 날짜, 날짜 칸 이름, 백분율, 단위, `a / b`          | Calendar, Scheduler, TimePicker, ColorPicker, Image, DataTable, Splitter, `resize-handle/`, `slides/`, TextArea, Select |
| [`locale.ts`](#localets)                         | `IdsLocale`, `IdsMessages` 타입과 `defineIdsLocale`                                    | `IdsProvider`, `translate.ts`, `messages.ts`, `src/locales/*`, `src/index.ts` |
| [`lib/list-styles.ts`](#liblist-stylests)               | 팝업 안 목록의 옵션, 머리, 구분선, 검색 줄 클래스 조각                                | Select, ChipField, Menu, `field-popup/`                                                                                                                                                                               |
| [`messages.ts`](#messagests)                     | 컴포넌트가 스스로 그리는 문구의 한국어 기본값, `IdsMessageKey`, 기본 locale, 문구 채우기 | [translate.ts](#translatets), `date-locale.ts`, `locale.ts` |
| [`lib/motion.ts`](#libmotionts)                         | 움직임 줄이기 설정 읽기, `--ids-motion-*` 토큰의 ms, 시트의 easing                    | Image, `zoom-pan/` |
| [`overlay/`](./overlay/README.md)                | 오버레이의 레이어 스택, top layer, presence, 위치 계산, modal 레이어                  | Alert, Image, `field-popup/` |
| [`lib/paragraph.ts`](#libparagraphts)                   | `<p>` 안에 든 블록 요소 찾기                                                          | `hooks/use-paragraph-ref.ts` |
| [`hooks/use-paragraph-ref.ts`](#hooksuse-paragraph-refts) | `<p>` 로 그리는 Description 파트의 ref, 안에 든 블록 요소 경고                       | Card, Item, Empty, Alert, Field |
| [`lib/pressable.ts`](#libpressablets)                   | 클릭이 안쪽 컨트롤에서 시작했는지 보는 함수                                           | `hooks/use-pressable.ts`, `hooks/use-surface.ts`                                                                                                                                                                                                  |
| [`hooks/use-pressable.ts`](#hooksuse-pressablets)       | `div` 가 `button` 처럼 눌리게 하는 hook                                               | Button, `hooks/use-surface.ts`                                                                                                                                                                                                  |
| [`resize-handle/`](./resize-handle/README.md)    | 크기 조절 손잡이의 키 표, separator ARIA, 포인터 끌기, 클래스 조각, 가장자리와 모서리 손잡이 | DataTable, Resizable, Splitter, TextArea                                                                                                                                                                                                   |
| [`lib/search-text.ts`](#libsearch-textts)               | 검색어로 항목을 거르는 글자 비교(대소문자, 폭, 악센트 무시)                           | Select, ChipField, Menu                                                                                                                                                                                               |
| [`surfaces/lib/segment-surface.ts`](#surfaceslibsegment-surfacets)       | 트랙 위에 고른 칸을 띄우는 모양과 칸 높이                                             | SegmentedControl, Tabs(`segmented`) |
| [`surfaces/lib/slider-surface.ts`](#surfaceslibslider-surfacets)         | 슬라이더 트랙의 가장자리와 thumb 모양                                                 | Slider, ColorPicker                                                                                                                                                                                                   |
| [`slides/`](#slides)                             | Embla Carousel 을 감싼 슬라이드 엔진, 장마다의 ARIA, 키, 넘김 알림                    | Carousel, Image |
| [`lib/state-props.ts`](#libstate-propsts)               | state 를 받는 `className`, `style`, `children` 의 타입과 풀이 함수                    | Accordion, Avatar, AvatarGroup, Badge, Card, Chip, Image, Item, ColorPicker, Select, ChipField, ColorField, FileField                                                                                                 |
| [`lib/status-palette.ts`](#libstatus-palettets)         | 상태 알림의 color scheme, 기본 아이콘, 알리는 강도                                    | Alert                                                                                                                                                                                                                 |
| [`hooks/use-surface.ts`](#hooksuse-surfacets)           | 통째로 누르는 카드와 목록 행의 누르기와 인터랙션 상태                                 | Card, Item                                                                                                                                                                                                      |
| [`hooks/use-pressable-child.ts`](#hooksuse-pressable-childts) | `asChild` 자식이 누를 수 있는 요소인지, JSX 와 그려진 DOM 으로 판단                 | Card, Item |
| [`hooks/use-labelling.ts`](#hooksuse-labellingts)       | 누르는 표면을 Title, Description 과 잇는 id 상태                                      | Card, Item                                                                                                                                                                                                      |
| [`hooks/use-registered-id.ts`](#hooksuse-registered-idts) | 파트가 마운트된 동안 자기 id 를 루트에 등록하는 hook                                | Card, Item, Chip, `field-popup/`                                                                                                                                                                                                      |
| [`parts/surface-trigger.tsx`](#partssurface-triggertsx)     | 누르는 표면의 Title 안에 그리는 버튼                                                  | Card.Title, Item.Title                                                                                                                                                                                                |
| [`hooks/use-surface-trigger-space.ts`](#hooksuse-surface-trigger-spacets) | Title 버튼 위에서 눌린 Space 만 클릭으로 받는 키 핸들러                  | `parts/surface-trigger.tsx`                                                                                                                                                                                                |
| [`temporal-field/`](./temporal-field/README.md)  | 날짜, 시간 필드의 본체                                                                | DateField, TimeField, DateTimeField                                                                                                                                                                                   |
| [`text-control/`](./text-control/README.md)      | 글자 입력 필드의 셸, Clear, 값 추적 hook                                              | TextField, PasswordField, NumberField, TelField, TextArea                                                                                                                                                             |
| [`surfaces/lib/toggle-surface.ts`](#surfaceslibtoggle-surfacets)         | 켜진 모양을 그리는 toggle variant                                                     | Toggle, IconToggle                                                                                                                                                                                                    |
| [`translate.ts`](#translatets)                   | `IdsProvider` 의 `locale` context 와 `useInternalTranslate`, `useInternalProviderLocale`, `useInternalIntlWords` | `IdsProvider`, 문구를 그리는 모든 컴포넌트                                                                                                                                                                            |
| [`hooks/use-checked-writes.ts`](#hooksuse-checked-writests) | 바깥 코드가 `input.checked` 에 직접 쓴 값을 알아채는 hook                             | Checkbox, Radio                                                                                                                                                                                                       |
| [`hooks/use-copy-feedback.ts`](#hooksuse-copy-feedbackts)   | 클립보드에 쓰고 1.5초 동안 복사했다고 알리는 hook                                    | CodeBlock.Copy, Message.Copy, ColorPicker.Copy |
| [`zoom-pan/`](./zoom-pan/README.md)              | 그림의 확대, 이동, 관성, 아래로 쓸어 닫기 제스처                                      | Image |

## lib/accessible-name.ts

스스로 이름을 지을 수 없는 컴포넌트(랜드마크, 목록, 그림)가 앱에게서 이름을 받게 하는 타입과 경고입니다.

### 쓰는 곳

- Breadcrumb, Calendar, MessageScroller, Pagination, PromptInput, QRCode, Scheduler, Sidebar, Stepper, Timeline: props 타입에 `AccessibleName` 을 더하고 루트에서 `useInternalRequiredName` 을 부릅니다.
- Chart, OTPField, Rating: 타입은 그대로 두고 `useInternalUnnamedWarning` 만 부릅니다. Field 안에서는 Field.Label 이 `aria-labelledby` 로 이름을 주고, Chart 는 Chart.Title 이 이름이 되기 때문입니다.
- `temporal-field/`: DateField, DateTimeField 의 팝업 Calendar 에 필드의 이름을 넘기는 `picker.name` 의 타입입니다.

### 쓰는 법

```tsx
// components/navigation/pagination/index.tsx
export type Props = Omit<ComponentProps<'nav'>, 'onChange'> & AccessibleName & { ... };

// components/navigation/pagination/root.tsx
useInternalRequiredName('Pagination', props);

// components/form/rating/root.tsx
useInternalUnnamedWarning('Rating', !readOnly && !hasAccessibleName({ 'aria-label': ariaLabel, 'aria-labelledby': ariaLabelledby }));
```

### 왜 이렇게

- `AccessibleName` 은 `aria-label` 과 `aria-labelledby` 중 하나만 받는 union 입니다. 둘 다 없으면 타입 오류라, 앱이 이름을 잊지 않습니다. 기본 문구는 두지 않습니다. "페이지 탐색" 같은 기본값은 한 화면에 둘이 있으면 구분되지 않고, 화면의 맥락을 모릅니다.
- 타입을 우회한 호출(JavaScript, 캐스트, 빈 문자열)을 위해 개발 모드에서 한 번 경고합니다. 빈 칸만 있는 문자열도 이름이 없는 것으로 봅니다.
- 경고는 `isDevelopment` 로 거르므로 배포 빌드에서는 사라집니다. 컴포넌트마다 한 번만 냅니다(`componentsWarnedAbout`).

### 알아둘 것

- `Omit<Props, ...>` 은 union 을 하나로 합쳐 이름을 선택 사항으로 바꿉니다. 파트 타입을 루트 타입에서 `Omit` 으로 만들 때는 이름이 필수가 아니게 됩니다.
- union 을 펼친(`{...props}`) 뒤에 `aria-label` 을 따로 적으면 타입 오류가 납니다. 이름을 한 객체 안에 넣어 펼칩니다.

## parts/arc.tsx

Spinner 와 CircularProgress 가 그리는 원호의 SVG 와 치수입니다.

### 쓰는 곳

- Spinner: `Arc` 를 그대로 그립니다.
- CircularProgress: `Track`, `Indicator` 파트가 `<circle>` 을 직접 그리고 `ARC_RADIUS`, `ARC_CIRCUMFERENCE` 만 가져갑니다.

### 쓰는 법

```tsx
// components/feedback/spinner/root.tsx
<Arc
  {...rest}
  ref={mergedRef}
  ratio={0.25}                  // 둘레의 1/4 만 그린다
  width={SIZE_WHEN_UNSTYLED}    // '1em'. 클래스가 아니라 속성
  height={SIZE_WHEN_UNSTYLED}
  className={root({ className: resolvedClassName })}
  trackClassName={track()}
/>

// components/feedback/circular-progress/parts/indicator.tsx (CircularProgress.Indicator)
<circle
  {...circleGeometry}           // cx, cy 12, r ARC_RADIUS, strokeWidth 3 (circle.ts)
  strokeDasharray={ARC_CIRCUMFERENCE}
  strokeDashoffset={ARC_CIRCUMFERENCE * (1 - ratio)}
  className={styles.indicator({ className: resolve(className, state) })}
/>
```

### 왜 이렇게

- `Arc` 는 크기와 애니메이션을 정하지 않고 호출하는 쪽에 맡깁니다. Spinner 가 `size-*` 클래스를 가지면 버튼의 아이콘 크기 규칙(`[&_svg:not([class*='size-'])]`, [surfaces/lib/control-surface.ts](#surfaceslibcontrol-surfacets))이 그 Spinner 를 건너뜁니다.
- 그래서 Spinner 는 기본 크기를 `width`, `height` 속성(`1em`)으로 줍니다. 버튼 안에서는 위 규칙의 CSS 가 이 속성을 이깁니다.
- 표시 원은 `origin-center -rotate-90` 으로 12시에서 시작합니다. `strokeDashoffset` 을 `둘레 * (1 - ratio)` 로 두면 `ratio` 만큼만 그려집니다.
- CircularProgress 는 Track 과 Indicator 가 따로 쓰는 파트라서, 두 원을 한 번에 그리는 `Arc` 대신 치수만 가져갑니다. 같은 상수를 써서 Spinner 와 같은 원이 됩니다.

### 알아둘 것

- `ARC_RADIUS`, `strokeWidth`(3), `viewBox`(`0 0 24 24`)를 바꾸면 CircularProgress 도 같이 고칩니다. CircularProgress 는 `strokeWidth` 를 `circle.ts` 에, `viewBox` 를 `root.tsx` 에 따로 적습니다.
- `Arc` 에 `size-*` 나 `animate-*` 클래스를 넣지 않습니다. 둘 다 `Spinner.Style` 이 정합니다.

## surfaces/lib/control-surface.ts

버튼류 컨트롤이 자기 `tv` 에 넣는 클래스 조각입니다. `base`, `size`, `variant`, `colorScheme`, `compoundVariants` 다섯 묶음입니다.

### 쓰는 곳

| 컴포넌트       | 가져가는 조각                                                                    |
| -------------- | -------------------------------------------------------------------------------- |
| Button         | `base`, `size`, `variant`, `colorScheme`, `compoundVariants`                     |
| Toggle         | `base`, `size`, `colorScheme`. variant 와 compound 는 [surfaces/lib/toggle-surface.ts](#surfaceslibtoggle-surfacets) |
| IconButton     | `base`, `variant`, `colorScheme`, `compoundVariants`. 크기는 [surfaces/lib/icon-square.ts](#surfaceslibicon-squarets) |
| IconToggle     | `base`, `colorScheme`. variant 와 compound 는 toggle-surface, 크기는 icon-square |
| FloatingButton | `base`, `colorScheme`, `neutralKeepsThePrimaryRing`. variant 는 자기 `opaqueFills` |

### 쓰는 법

```tsx
// components/action/button/style.ts
export const buttonStyle = tv({
  base: controlSurface.base,
  variants: {
    variant: controlSurface.variant,
    colorScheme: controlSurface.colorScheme,
    size: controlSurface.size,
  },
  compoundVariants: controlSurface.compoundVariants,
  defaultVariants: { variant: 'solid', colorScheme: 'primary', size: 'standard' },
});

// components/action/icon-toggle/style.ts
export const iconToggleStyle = tv({
  base: [controlSurface.base, iconSquare.base],
  variants: {
    variant: toggleSurface.variant,
    colorScheme: controlSurface.colorScheme,
    size: iconSquare.size,
  },
  compoundVariants: toggleSurface.compoundVariants,
  defaultVariants: { variant: 'ghost', colorScheme: 'primary', size: 'standard' },
});
```

### 왜 이렇게

- `colorScheme` 은 `scheme-{계열}` 클래스 하나만 붙입니다. variant 는 계열 자리에 `scheme` 을 쓴 utility(`bg-scheme-solid`, `text-on-scheme-solid`, `bg-scheme-soft`, `text-scheme`)만 읽습니다. 그래서 variant 와 scheme 의 조합마다 클래스를 따로 쓰지 않습니다.

| variant | 클래스 |
| --- | --- |
| solid | `bg-scheme-solid text-on-scheme-solid`, `state-fill` |
| soft | `bg-scheme-soft text-on-scheme-soft`, `state-scheme` |
| outline | `bg-control-outline text-neutral-strong inset-ring-control-outline` |
| ghost | `bg-transparent text-neutral-strong` |
| glossy | `bg-scheme-solid text-on-scheme-solid`, 광택, `inset-ring-black/20` |
| transparent | `bg-transparent text-neutral-strong`, 불투명도 |

- prop 조합이 고르는 것은 `compoundVariants` 에 있습니다. 토큰으로 만들지 않습니다.
  - `colorScheme: 'neutral'` 은 `focus-ring`(primary ring) 입니다. 나머지는 `base` 의 `focus-ring-scheme`(`border-scheme-strong` ring) 입니다. `.scheme-neutral` 의 `border-scheme-strong` 은 `border-neutral` 이라 ring 이 보이지 않기 때문입니다.
  - 상태 계열(danger, success, warning, info)의 outline, ghost 는 `quietInStatusColor`(`text-scheme state-scheme`), transparent 는 `text-scheme` 입니다. 브랜드와 neutral 의 outline, ghost 는 `text-neutral-strong` 그대로입니다.
- hover 와 press 색 변수는 없습니다. 모두 `pressStates`(`state-layer data-hovered:state-hover data-active:state-press`)를 씁니다.
  - solid 는 `state-fill` 을 더합니다. 층이 검정 hover 10%, press 18% 라 채움이 같은 색의 진한 쪽으로 갑니다.
  - `state-scheme` 은 scheme 클래스가 정한 층(`--ids-state-layer-scheme`, `-hover`, `-press`)을 그립니다. 브랜드와 상태 계열은 계열 채움 8% / 12%, neutral 은 글자색 6% / 10% 입니다.

    | scheme | soft 층 | outline, ghost 층 |
    | --- | --- | --- |
    | primary, secondary, tertiary | 계열 채움 8% / 12% | 글자색 6% / 10% |
    | neutral | 글자색 6% / 10% | 글자색 6% / 10% |
    | danger, success, warning, info | 계열 채움 8% / 12% | 계열 채움 8% / 12% |

  - 계열 채움 층은 빨간 버튼이 hover 때 거뭇해지지 않고 더 붉어지게 합니다.
  - IdsProvider 가 이 층들 아래에서도 글자 대비를 지키는 단계를 고릅니다(`theme-roles.ts` 의 `underStateLayers`). `tests/tokens-contrast.test.ts` 가 확인합니다.
  - `base` 의 `transition-[…]` 에 `--ids-state-opacity` 가 있어 층이 다른 색과 함께 바뀝니다.
- outline 은 컴포넌트 토큰 `bg-control-outline` 과 `inset-ring-control-outline` 입니다. 라이트는 `bg-base` 면에 `border-neutral` 테두리, 다크는 `bg-block` 면에 `border-neutral-strong` 테두리라 `bg-surface` 위에서도 면보다 밝고 테두리가 보입니다. `dark:` 클래스는 쓰지 않습니다.
- scheme 은 상속하지 않습니다. 기본값이라도 `tv` 의 `defaultVariants` 가 자기 클래스를 붙이므로, danger Alert 안의 Button 도 자기 primary 로 그립니다.
- `glossy` 는 state layer 를 쓰지 않습니다. `state-layer` 가 `background-image` 를 차지하는데 glossy 의 광택도 `background-image` 입니다. 위쪽이 밝은 `bg-linear-to-b from-white/20` 광택, 안쪽 위 1px 하이라이트(`inset-shadow`), 채움 위에 검정 20% 를 얹은 가장자리(`inset-ring-black/20`), `shadow-sm` 입니다. hover 는 광택을 `from-white/30` 으로 밝히고, press 는 광택과 그림자를 빼고 안쪽 그림자로 눌려 들어갑니다.
- `transparent` 는 어느 상태에서도 배경을 칠하지 않습니다. hover 는 `opacity-70`, press 는 `opacity-40` 입니다. 그래서 `transition` 에 `opacity` 를 더합니다.
- `SurfaceVariant` 는 `transparent` 를 뺀 variant 입니다. Toggle, Group(ToggleGroup 포함), Pagination, Tabs, Carousel 과 Image 의 버튼이 받습니다. 배경 없이 글자 색만 바뀌는 상태를 이 컴포넌트들에 들이지 않기 위해서입니다.
- scheme 색은 solid, soft, glossy 만 씁니다. 브랜드의 outline 과 ghost 는 neutral 이고, 브랜드 색은 focus 에 남깁니다. shadcn/ui 가 primary 버튼 옆의 보조 버튼을 조용하게 두는 방식입니다.
- `trimBesideIconOrSpinner`: 라벨 옆의 아이콘은 그쪽 가장자리에 이미 시각적 무게를 더하므로, 아이콘이 있는 쪽의 padding 을 줄입니다. standard 는 `px-4` 에서 `ps-3`/`pe-3`, tiny 는 `px-3` 에서 `ps-2.5`/`pe-2.5` 입니다.
- Spinner 도 svg 이고, Spinner 가 함께 그리는 `role="status"` span 과 `aria-hidden` 장식도 가장자리의 아이콘으로 칩니다. 그래서 로딩 중에 아이콘을 Spinner 로 바꿔도 라벨이 움직이지 않습니다.
- `size-*` 클래스가 없는 svg 는 아이콘 토큰 크기(`--ids-size-icon-standard`, `--ids-size-icon-tiny`)를 따릅니다.
- 로딩은 disabled 와 `<Spinner />` 를 합친 상태입니다. `aria-busy` 인 컨트롤은 거절이 아니라 작업 중으로 보여야 하므로 `cursor-progress` 를 쓰고, `cursor-not-allowed` 는 `not-aria-busy` 일 때만 씁니다.

### 알아둘 것

- 클래스는 모두 `cn('...')` 안의 리터럴입니다. 접두사와 크기를 조합해 만든 클래스는 Tailwind 가 생성하지 않고, 경고 없이 적용되지 않습니다. `trimBesideIconOrSpinner` 가 standard 와 tiny 를 따로 적는 이유입니다.
- `cn` 은 `scheme-*`, `focus-ring`/`focus-ring-scheme`/`focus-ring-current`, `state-scheme`/`state-fill` 을 각각 한 class group 으로 압니다(`utils/cn.ts`). 뒤에 온 것만 남습니다.
- `schemes` 는 `satisfies Record<ControlColorScheme, string>` 이라 `ControlColorScheme` 과 `schemes` 중 한쪽만 고치면 타입 검사가 실패합니다.
- 아이콘만 있는 컨트롤은 `size` 대신 `iconSquare.size` 를 씁니다. `size` 의 padding 과 trim 이 정사각형을 깹니다.

## lib/corner-shape.ts

모서리 하나의 계산된 `corner-*-shape` 를 초타원 지수로 바꿉니다. 테마의 `cornerShape: 'squircle'` 에서 모서리를 따라 그리는 코드가 원 대신 초타원을 쓰게 합니다.

### 쓰는 곳

- `resize-handle/`: `endEndCornerExponent` 가 끝 아래 모서리의 지수를 읽고, `gripArc` 가 그 초타원을 따라 손잡이를 그립니다.
- ScrollArea: `geometry.ts` 가 위 왼쪽 모서리의 지수로 막대 끝을 곡선에서 띄웁니다.
- Image: `flip.ts` 가 뷰어를 열고 닫을 때 썸네일 모서리 모양으로 자릅니다(`insetClipPath`).
- Drawer: `background-scale.ts` 가 뒤 페이지를 squircle 로 자르고, 반지름에 `cornerRadiusScale` 을 곱합니다.
- Badge: `use-badge-inset.ts` 가 배지가 붙는 모서리의 지수로 곡선 위 지점을 구합니다.

### 쓰는 법

```ts
const style = getComputedStyle(element);
cornerExponent(style, 'bottom-right'); // round 2, squircle 4, superellipse(k) 2^k
cornerRadiusScale(style); // --ids-corner-radius-scale, squircle 을 그리는 브라우저에서 1.84

insetClipPath({ width, height }, { top, right, bottom, left }, radius, exponent);
// 지수 2: inset(... round r), 그 밖: 같은 자리를 초타원 모서리로 도는 path()
```

### 왜 이렇게

- CSS 의 `superellipse(k)` 는 `|x|ⁿ + |y|ⁿ = 1` 에서 `n = 2^k` 입니다. `round` 는 `k = 1`(원), `squircle` 은 `k = 2` 입니다.
- 브라우저는 키워드를 그대로 두기도 하고 `superellipse(2)` 로 풀기도 해서, 둘 다 읽습니다.
- `clip-path` 의 `inset(... round)` 는 `corner-shape` 를 따르지 않고 늘 원입니다. 그래서 squircle 은 모서리마다 초타원 4분의 1 을 16 토막의 직선으로 도는 `path()` 로 자릅니다.
- `path()` 는 반지름이 0 이어도 같은 명령 수를 냅니다. 두 값 사이를 `transition` 과 Web Animations 가 점마다 보간합니다.
- `k < 1`(안으로 파인 모서리, `bevel`, `notch`, `scoop`)과 읽지 못한 값은 원으로 둡니다. IDS 테마는 `round` 와 `squircle` 만 씁니다.

### 알아둘 것

- `corner-shape` 를 모르는 브라우저는 값이 비어 있어 원(2)을 돌려줍니다. 그 브라우저는 모서리도 원으로 그립니다.
- 지수 계산을 바꾸면 Resizable, TextArea 의 모서리 손잡이와 ScrollArea 막대 끝이 함께 바뀝니다.

## lib/corner-geometry.ts

계산된 스타일에서 모서리 하나의 반지름을 px 로 읽고, 그 모서리 곡선의 45도 지점이 모서리에서 얼마나 들어와 있는지 구합니다. 곡선을 피하거나 곡선 위에 붙는 코드가 같은 식을 쓰게 합니다.

### 쓰는 곳

- ScrollArea: `geometry.ts` 의 `readShape` 가 네 모서리 반지름을 읽어 테두리 두께를 빼고, `cornerSquareFits` 가 두 막대가 만나는 모서리에 corner 칸이 들어가는지 봅니다.
- Badge: `use-badge-inset.ts` 가 `cornerRadii` 로 감싼 요소의 모서리 반지름을 읽고, `--badge-inset-x` 와 `--badge-inset-y` 로 배지 중심을 곡선 위에 둡니다.

### 쓰는 법

```ts
const style = getComputedStyle(element);
const radius = cornerRadius(style, 'top-right', Math.min(width, height));
// ScrollArea: '50%' 는 짧은 변 기준으로 풀고, 아주 큰 값은 짧은 변의 절반에서 멈춘다

const { x, y } = cornerRadii(style, width, height)['top-right'];
// Badge: 가로는 너비, 세로는 높이로 풀고, CSS 처럼 넘치는 반지름을 모두 같은 비율로 줄인다

diagonalInset(radius, cornerExponent(style, 'top-right'));
// radius × (1 − 2^(−1/n)). 원(n = 2) 은 0.293r, squircle(n = 4) 은 0.159r
```

### 왜 이렇게

- `|x|ⁿ + |y|ⁿ = 1` 위에서 x = y 인 점은 `2^(−1/n)` 이라, 모서리에서 두 변 쪽으로 똑같이 `r(1 − 2^(−1/n))` 들어와 있습니다.
- CSS 는 이웃 모서리 반지름의 합이 변보다 길면 모든 모서리 반지름에 같은 비율을 곱해 줄입니다. `cornerRadii` 는 그 계산을 그대로 따라서 `rounded-tl-full` 처럼 한 모서리만 큰 요소와 타원 모서리에서도 그려진 곡선과 맞습니다.
- `cornerRadius` 는 짧은 변의 절반에서 자르는 간단한 근사입니다. 네 모서리가 같은 정사각형과 알약 모양에서는 `cornerRadii` 와 같고, ScrollArea 가 씁니다.

### 알아둘 것

- `cornerRadius` 는 테두리 바깥 곡선의 반지름입니다. 테두리 안쪽 곡선이 필요하면 ScrollArea 처럼 테두리 두께를 뺍니다.
- `diagonalInset` 을 바꾸면 ScrollArea 막대 끝과 corner 칸, Badge 위치가 함께 바뀝니다.

## date-locale.ts

BCP 47 locale 태그를 풀이하고, 날짜와 시각의 locale 데이터를 브라우저의 `Intl` 에서 읽는 함수입니다. 날짜 컴포넌트는 locale 데이터를 이 모듈에서만 가져옵니다.

### 쓰는 곳

- `resolveLocale`: Calendar, TimePicker, DateField, TimeField, DateTimeField
- `warnWhenTagLeavesLanguage`: `IdsProvider`. locale 의 `tag` 가 `language` 가 아닌 언어면 개발 중에 태그마다 한 번 경고합니다. `resolveLocale` 로 태그를 검사한 뒤 `Intl.Locale` 의 `language` 와 비교합니다.
- `dateFormatter`: [temporal-field](./temporal-field/README.md#libformatts) 의 `format.ts`, Calendar 의 `day-picker-locale.ts`
- `formatPart`, `numberFormatter`: Calendar 의 `day-picker-locale.ts`
- `hourCycleOf`: TimePicker 의 `time.ts` (`resolveHourCycle`)
- `periodFirst`, `periodLabel`: TimePicker
- `numericDate`, `numericDateParts`, `dateOrder`, `monthNamed`, `nativeDigits`: DateField 의 `parse.ts`, temporal-field 의 `format.ts`
- `weekStartOf`: Calendar, Scheduler
- `withWeekStart`: Scheduler 의 날짜 이동 달력

### 쓰는 법

```ts
// components/form/time-field/root.tsx
const dateLocale = resolveLocale(providerLocale); // 'ko-KR' 같은 BCP 47 태그. 없으면 DEFAULT_LOCALE

// components/data/calendar/root.tsx
weekStartsOn={weekStartOf(locale)}

// components/data/calendar/lib/day-picker-locale.ts
formatDay: (date) => formatPart(date, 'day', locale, { day: 'numeric' }),

// components/data/scheduler/parts/toolbar.tsx
<LanguageContext value={{ ...language, tag: withWeekStart(locale, weekStartsOn) }}>

// components/form/date-field/lib/parse.ts
const month = monthNamed(word, locale) ?? monthNamed(word, FALLBACK_MONTH_LOCALE);
```

| 함수                   | 돌려주는 것                                                            | ko-KR       | en-US        | de-DE        |
| ---------------------- | ---------------------------------------------------------------------- | ----------- | ------------ | ------------ |
| `hourCycleOf`          | `resolvedOptions().hourCycle` 의 `12h` / `24h`                         | `12h`       | `12h`        | `24h`        |
| `periodFirst`          | 12시간제 `formatToParts` 에서 `dayPeriod` 가 `hour` 앞인가              | `true`      | `false`      | `false`      |
| `periodLabel(n)`       | `n * 12` 시의 `dayPeriod` 글자                                         | `오전` `오후` | `AM` `PM`  | `AM` `PM`    |
| `dateOrder`            | `numericDate` 의 `formatToParts` 에서 연, 월, 일 순서                  | `y M d`     | `M d y`      | `d M y`      |
| `numericDateParts`     | 그 부분들. 입력 힌트(`YYYY. MM. DD.`)가 된다                          |             |              |              |
| `monthNames`           | 월 이름(긴, 짧은, 날짜 안의 꼴과 홀로 쓰는 꼴)을 소문자로 → 월 번호    | `9월` → 9   | `sep` → 9    | `sept` → 9   |
| `nativeDigits`         | locale 의 기본 숫자 글자 → 0 ~ 9                                       |             |              |              |
| `weekStartOf`          | 주 시작 요일. `0`(일) ~ `6`(토)                                        | `0`         | `0`          | `1`          |
| `withWeekStart(l, 1)`  | 주 시작을 `-u-fw-` 확장으로 적은 태그                                   | `ko-KR-u-fw-mon` | `en-US-u-fw-mon` | `de-DE-u-fw-mon` |

### 왜 이렇게

- `resolveLocale` 은 `Intl.getCanonicalLocales` 로 태그를 검사하고 정규형(`ko-kr` → `ko-KR`)을 돌려줍니다. 어떤 태그든 import 없이 됩니다. locale 데이터는 런타임의 ICU 에 이미 있습니다.
- 인자를 생략하면 `DEFAULT_LOCALE`(`'ko-KR'`)을 씁니다. 날짜와 시간 컴포넌트는 `locale` prop 이 없고 가장 가까운 `IdsProvider` 의 `locale`([translate.ts](#translatets) 의 `useInternalProviderLocale`)을 넘깁니다. 주 시작과 숫자 체계도 그 태그의 `-u-fw-`, `-u-nu-` 확장으로 정합니다.
- `dateFormatter` 는 `@internationalized/date` 의 `DateFormatter` 입니다. 같은 locale 과 옵션의 `Intl.DateTimeFormat` 을 캐시하고, Chrome 의 `hour12` 버그를 피합니다.
- `withWeekStart` 는 태그에 이미 있는 `-fw-` 를 지우고 `-u-` 확장 안에 다시 적습니다. Scheduler 는 `useScheduler` 의 `navigation.weekStartsOn` 을 Calendar 에 넘길 prop 이 없어서, 이 태그를 `LanguageContext` 로 내려 줍니다.
- `periodFirst`, `dateOrder`, `monthNames`, `nativeDigits` 는 locale 마다 한 번 계산합니다(`memoize`).
- `weekStartOf` 는 알려진 일요일(`A_SUNDAY`)이 그 locale 의 주에서 몇 번째 날인지(`getDayOfWeek`)로 주 시작을 거꾸로 구합니다. `getDayOfWeek` 은 `Intl.Locale` 의 주 정보와 `-u-fw-` 확장을 따릅니다.
- `monthNames` 는 날짜 안의 꼴(`{ day, month }` 의 `month` 부분)과 홀로 쓰는 꼴(`{ month }`)을 모두 담습니다. 러시아어처럼 두 꼴이 다른 언어가 있습니다. 끝의 `.`(`oct.`, `Sept.`)은 떼고 비교합니다.

### 알아둘 것

- BCP 47 태그가 아닌 값(`'de_DE'`, 빈 문자열, 문자열이 아닌 객체)은 `IdsError` 입니다(`invariant`). 개발 빌드에서만 알리는 경고가 아닙니다.
- 결과는 런타임의 ICU 데이터입니다. 서버(Node)와 브라우저의 ICU 버전이 다르면 글자가 조금 다를 수 있습니다.
- `dayPeriod` 부분이 없는 locale 이면 `periodLabel` 은 `AM` / `PM` 입니다.

## lib/drag-surface.ts

끌어서 옮기는 컴포넌트가 함께 쓰는 모양과 함수입니다. 끄는 동안의 모습과 끌기를 마친 뒤의 처리가 컴포넌트마다 달라지지 않게 합니다.

### 쓰는 곳

- Sidebar: `sortable.tsx` 가 메뉴 항목을 끌 때 씁니다. `style.ts` 의 `dropLine`, `dragPreview` 슬롯이 이 조각을 가져갑니다.
- BlockEditor: `editor/drag-handle/handle.tsx` 가 블록을 끌 때 씁니다. 같은 선을 ProseMirror dropcursor(`dropCursor` 슬롯)에도 입혀서, 파일을 끌어 놓을 때도 선이 같습니다.
- Scheduler: `drag.tsx`, `movable.tsx` 가 일정을 끌 때 씁니다. 일정은 복사본 대신 자기 자신이 15분 칸에 맞춰 움직이므로, `style.ts` 의 `movable` 슬롯이 끄는 동안 `lifted` 를 씁니다.

### 쓰는 법

```ts
dragSurface.dropLine; // primary 선, 시작 끝에 속이 빈 점. 부모는 relative, 위치와 너비는 style 로 준다
dragSurface.preview; // DragOverlay 안 복사본: bg-base, opacity-75, shadow-lg, grabbing 커서
dragSurface.lifted; // 제 색을 지킨 채 들려 움직이는 항목: preview 에서 bg-base 만 뺀 것

swallowTheClickThatEndsADrag(); // onDragEnd 에서 부른다
swallowTheSpaceKeyupThatWouldPress(); // 버튼 위에서 Space 로 집거나 놓을 때 keydown 에서 부른다
```

### 왜 이렇게

- 선의 점은 `--ids-bg-current` 로 속을 칠합니다. 페이지, 카드, 팝업 어디 위에서도 점이 뚫린 모양으로 보입니다.
- 끌기를 마치면 브라우저가 포인터 아래 요소에 `click` 을 한 번 보냅니다. 그대로 두면 놓은 자리의 링크, Editor 의 블록 메뉴, 일정의 제목 버튼이 눌립니다. 그래서 다음 `click` 하나를 capture 단계에서 막고, 곧바로 이어지는 task 에서 그 막음을 풉니다.
- 버튼은 Space 를 뗄 때 눌립니다. Space 로 항목을 집거나 놓으면 이어지는 `keyup` 이 그 버튼을 누르므로, 다음 Space `keyup` 하나의 기본 동작을 막습니다.

### 알아둘 것

- 선, 복사본, 들어 올린 모양을 바꾸면 이 모듈을 쓰는 모든 컴포넌트의 끌기가 함께 바뀝니다.

## hooks/use-drag-sensors.ts

dnd-kit 끌기를 시작하는 규칙을 한곳에 둔 hook 입니다. 끌어 옮기는 컴포넌트가 모두 같은 조건에서 끌기를 시작합니다.

### 쓰는 곳

- Sidebar: `sortable.tsx` 가 메뉴 항목을 끌 때 씁니다.
- Scheduler: `drag.tsx` 가 일정을 옮기거나 빈 칸을 고를 때 씁니다.
- BlockEditor: `editor/drag-handle/handle.tsx` 가 블록을 끌 때 `touch: false` 로 씁니다.

### 쓰는 법

```tsx
const sensors = useInternalDragSensors(); // 마우스와 터치
const sensors = useInternalDragSensors({ touch: false }); // 마우스만

<DndContext sensors={sensors}>...</DndContext>
```

### 왜 이렇게

- 마우스는 4px 를 움직여야 끌기가 시작됩니다. 그 전에 떼면 그냥 누른 것이라 `onClick` 이 그대로 불립니다.
- 터치는 250ms 를 누르고 있어야 시작되고, 그동안 5px 까지는 움직여도 됩니다. 그 전에 움직이면 스크롤입니다.
- BlockEditor 의 블록 손잡이는 마우스를 블록 위에 올렸을 때만 보입니다. 터치에는 올려 두는 동작이 없어 손잡이를 잡을 수 없으므로 터치 sensor 를 넣지 않습니다.
- 스타일 조각을 담은 `lib/drag-surface.ts` 와 파일을 나눴습니다. 그 조각은 `style.ts` 가 가져가는데, hook 이 같은 파일에 있으면 `'use client'` 가 붙어 서버에서 `X.Style()` 을 부를 수 없습니다.

### 알아둘 것

- 값을 바꾸면 Sidebar, Editor, Scheduler 의 끌기 시작 조건이 함께 바뀝니다.

## lib/decimal.ts

step 계산에 쓰는 정확한 십진수 `Decimal` 입니다. decimal.js 의 `Decimal.clone()` 으로 만든 생성자입니다.

### 쓰는 곳

- NumberField: `number-step.ts` 의 `snapToStep`, `clampToStep`, `isOnStep`, `addDecimal`, `shiftDecimal`
- Slider: `slider-math.ts` 의 `snap`, `stepMarks`

### 쓰는 법

```ts
// components/form/slider/lib/slider-math.ts
const offset = new Decimal(raw).minus(min).toNearest(step, Decimal.ROUND_HALF_CEIL);
return clamp(offset.plus(min).toNumber(), min, max);
```

### 왜 이렇게

- `0.1 + 0.2` 가 `0.30000000000000004` 가 되는 부동소수점 오차 없이 step 에 맞춥니다. step 에 맞추는 규칙만 IDS 코드이고, 연산은 패키지가 합니다.
- 칸은 `toNearest(step, 반올림)` 하나로 구합니다. 가장 가까운 칸은 `ROUND_HALF_CEIL`(절반이면 위로, `Math.round` 와 같음), 위 칸은 `ROUND_CEIL`, 아래 칸은 `ROUND_FLOOR` 입니다.
- 전역 `Decimal` 이 아니라 `clone()` 한 생성자입니다. 앱이 `Decimal.set()` 으로 정밀도나 반올림을 바꿔도 IDS 의 계산은 그대로입니다.
- 정밀도는 700 자리입니다. decimal.js 는 덧셈 결과도 정밀도에서 자르는데, 두 number 의 합은 가장 큰 자리(10^308)부터 가장 작은 자리(10^-324)까지 약 650 자리가 필요합니다.

### 알아둘 것

- 설정을 바꾸면 NumberField 와 Slider 의 모든 칸 계산이 함께 바뀝니다.
- `div` 는 나누어떨어지지 않으면 700 자리까지 계산합니다. 스크롤이나 드래그처럼 자주 도는 곳에서는 `toNearest` 를 쓰고 `div` 를 피합니다.

## surfaces/lib/field-surface.ts

텍스트류 필드의 상자(`fieldSurface`), 팝업을 여는 필드의 상자(`fieldTrigger`), 그 상자 안에 놓이는 ghost IconButton(`fieldAction`)의 클래스 조각입니다.

### 쓰는 곳

- `fieldSurface`: [text-control](./text-control/README.md) 의 `textControlStyle`, [temporal-field](./temporal-field/README.md), TextArea, 이 파일의 `fieldTrigger`
- `fieldTrigger`: Select, ChipField, ColorField, FileField
- `fieldAction.padded`: text-control 의 `action` 슬롯(각 필드의 Clear, NumberField 의 `Increment`, `Decrement`), PasswordField 의 보기 버튼
- `fieldAction.unpadded`: Select, ColorField, FileField 의 Clear, temporal-field 의 Clear 와 달력 버튼
- `FieldSurfaceVariant`: TextField, NumberField, TelField, PasswordField, TextArea, 이 파일의 `FieldTriggerVariant`(Select, ChipField, ColorField)

### 쓰는 법

```ts
// internal/text-control/index.tsx: 상자가 padding 을 가진다
export const textControlStyle = tv({
  slots: {
    root: ['inline-flex w-full min-w-0 cursor-text items-center', fieldSurface.base],
    action: fieldAction.base,
  },
  variants: {
    variant: {
      outline: { root: fieldSurface.variant.outline },
      soft: { root: fieldSurface.variant.soft },
      ghost: { root: fieldSurface.variant.ghost },
    },
    size: {
      standard: { root: fieldSurface.size.standard, action: fieldAction.padded.standard },
      tiny: { root: fieldSurface.size.tiny, action: fieldAction.padded.tiny },
    },
  },
});

// components/form/select/style.ts: trigger 가 상자를 채우고 padding 을 가진다
root: ['relative', fieldTrigger.base],
variant: {
  outline: { root: fieldTrigger.variant.outline },
  soft: { root: fieldTrigger.variant.soft },
  ghost: { root: fieldTrigger.variant.ghost },
},
size: {
  standard: { root: 'h-(--ids-size-control-standard) ...', trigger: 'gap-2 px-3', clear: fieldAction.unpadded.standard },
  tiny: { root: 'h-(--ids-size-control-tiny) ...', trigger: 'gap-1.5 px-2.5', clear: fieldAction.unpadded.tiny },
},
```

### 왜 이렇게

- TextField 의 컨테이너, Select 와 날짜 필드의 trigger, ChipField 가 모두 같은 상자를 그립니다. `variant` 는 강도만 정합니다: `outline` 은 컴포넌트 토큰 `bg-field-outline` 배경과 `inset-ring-field-outline` 테두리(다크는 850 배경에 700 테두리), `soft` 는 `bg-neutral-soft` 배경, `ghost` 는 배경과 테두리가 없습니다.
- 글자는 `text-neutral-strong` 입니다. 상자 안 버튼(`fieldAction`)은 `text-neutral` 에서 hover, press, 켜짐에 `text-neutral-strong` 로 바뀝니다.
- focus 와 invalid 색은 여기서 정하지 않습니다. `focus-ring` 이 이 파일이 그린 `inset-ring` 테두리의 색을 바꾸므로 그 상태를 되풀이해 적지 않습니다.
- `soft` 와 `ghost` 도 투명한 `inset-ring-1` 을 그립니다. `focus-ring` 은 inset ring 의 색만 바꾸므로, 폭이 있는 inset ring 이 있어야 focus 와 invalid 테두리가 보입니다.
- `fieldAction` 은 상자 안의 버튼(Clear, 보기 버튼, stepper, 달력 버튼)입니다. standard 는 36px 상자에 28px(`size-7`), tiny 는 32px 상자에 24px(`size-6`)라서 위아래로 4px 씩 남습니다. 양 끝의 버튼도 테두리에서 4px 떨어지도록 geometry 가 두 가지입니다.

| geometry   | 상자                                                           | 끝의 버튼                                                                                              |
| ---------- | -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `padded`   | 상자가 padding 을 가진다 (TextField 등)                        | 음수 margin 으로 padding 안에 들어간다. standard 는 12px(`px-3`) 중 8px, tiny 는 10px(`px-2.5`) 중 6px |
| `unpadded` | trigger 가 상자 끝까지 차서 상자에 padding 이 없다 (Select 등) | 들어갈 padding 이 없으므로 `me-1`, `first:ms-1` 로 4px 를 둔다                                         |

- trigger 가 상자 끝까지 차는 것은 상자 어디를 눌러도 팝업이 열리게 하기 위해서입니다.
- `fieldTrigger` 는 `fieldSurface.base` 에 flex layout 을 더하고, `variant`, `size` 는 `fieldSurface` 를 그대로 씁니다. `icon` 은 trigger 안 아이콘의 크기입니다.
- Select 와 ColorField 는 `fieldTrigger.size` 대신 padding 을 trigger 에 둡니다. trigger 가 상자를 채워야 어디를 눌러도 열리고, 그래서 상자 안의 Clear 는 `fieldAction.unpadded` 입니다. ChipField 는 상자가 padding 을 가지므로 `fieldTrigger.size` 를 씁니다.
- `fieldAction.base` 는 hovered, active, pressed 를 각각 적습니다. `interactiveDataProps` 가 셋 중 하나만 붙이기 때문입니다(pressed > active > hovered).

### 알아둘 것

- padding 을 가진 상자에는 `padded`, trigger 가 채우는 상자에는 `unpadded` 를 씁니다. 바꿔 쓰면 `padded` 는 테두리 너머로 밀리고, `unpadded` 는 padding 만큼 안쪽에 떠 보입니다.
- `size-7`, `size-6` 과 음수 margin 은 control 높이 토큰(36px, 32px)과 상자 padding 에 맞춘 값입니다. 둘 중 하나를 바꾸면 이 값도 다시 계산합니다.
- disabled 필드는 루트에서 이미 흐려집니다(`data-disabled:opacity-50`). ColorField 와 FileField 는 disabled Clear 가 한 번 더 흐려지지 않도록 `alreadyDimmedByField`(`data-disabled:opacity-100`)를 더합니다.
- `FieldSurfaceVariant` 에 값을 더하면 가져가는 컴포넌트의 `variants` 에도 각각 더해야 적용됩니다. Select, ChipField, ColorField 는 variant 타입이 `FieldTriggerVariant` 라서, 빠뜨리면 `satisfies Record<..., object>` 가 타입 오류를 냅니다. FileField 는 자기 `FileFieldVariant` 의 `variants` 를 따로 고칩니다.

## surfaces/lib/footer-band.ts

Card 와 Dialog 의 Footer 를 바닥 띠로 그리는 클래스 조각입니다. 위쪽 `border-neutral` 선과 `bg-block` 배경을 담습니다. 글자는 루트의 `text-neutral-strong` 를 그대로 씁니다.

### 쓰는 곳

- Card: `Card.Footer`. 좌우 가장자리까지 나가는 음수 margin 과 마지막 자식일 때의 아래 margin, 둥근 모서리는 Card 의 `style.ts` 가 더합니다.
- Dialog: `Dialog.Footer`. 스크롤하는 본문 밖, `Dialog.Content` 바닥에 놓입니다. 모서리는 `Dialog.Content` 의 `overflow-hidden` 이 깎습니다.

### 쓰는 법

```ts
footer: [
  'flex items-center gap-2',
  footerBand,
  '-mx-[calc(var(--card-pad)_-_var(--card-ring))] px-[calc(var(--card-pad)_-_var(--card-ring))]',
],
```

### 알아둘 것

- 배경은 component 토큰 `bg-block` 입니다. light 에서는 흰 `bg-surface` 아래 `neutral-50`, dark 에서는 `neutral-900` 인 `bg-surface` 아래 `neutral-850` 입니다. dark 에서는 위에 놓인 면일수록 밝으므로 띠도 면보다 반 단계 밝습니다. 850 은 이 반 단계를 위해 neutral 팔레트에 둔 단계이고, `bg-neutral-soft` 이 dark 에서 가리킵니다.
- dark 에서 띠는 outline 버튼의 채움(`bg-control-outline`)과 같은 850 입니다. 띠 위 outline 버튼은 `border-control-outline`(700) 테두리로 구분되고, light 에서 흰 면 위의 흰 outline 버튼과 같은 모양입니다.
- 글자색은 따로 두지 않습니다. `text-neutral-strong` 는 모든 neutral 배경에서 읽히는 본문 색입니다.
- 띠 위 버튼은 따로 맞추지 않습니다. hover 와 press 는 글자색을 덮는 state layer 라 띠 위에서도 보입니다.
- Card `ghost` 는 배경을 `bg-transparent` 로 덮어 선만 남깁니다.
- Card 의 띠는 outline 테두리(`--card-ring`) 1px 안쪽에서 멈춥니다. 테두리는 루트의 `inset-ring` 이라 자식 배경이 그 위를 덮기 때문입니다.

## lib/form-bridge.ts

폼 라이브러리 bridge(react-hook-form, TanStack Form)가 `Field` 의 컨트롤에 값을 잇는 공용 함수입니다.

### 쓰는 곳

- `src/react-hook-form.tsx`: `NativeField`(`register()` 를 잇는 `mergeBinding`)와 `ControlledField`(`value`, `checked` 모드).
- `src/tanstack-form.tsx`: 모든 모드.

### 쓰는 법

```tsx
// src/tanstack-form.tsx
bindControl={(original, control) =>
  mergeBinding(withoutDefaults(original), {
    name: field.name,
    [controlMode]: keepInputControlled(value, controlMode),
    onBlur: field.handleBlur,
    ...valueReports(control, controlMode, (next) => field.handleChange(next), {
      readsNativeEvents: false,
    }),
  })
}
```

### 왜 이렇게

- `mergeBinding`: 자식(소비자)의 핸들러가 먼저 돌고 라이브러리의 핸들러가 뒤에 항상 돕니다(`consumerFirstLibraryAlways`). 소비자가 `preventDefault` 해도 라이브러리는 값을 놓치지 않습니다. ref 는 `mergeRefs` 로 합칩니다.
- `withoutDefaults`: 값의 주인이 라이브러리라서 자식의 `defaultValue`, `defaultChecked` 를 뺍니다. 남기면 React 가 controlled 와 uncontrolled 를 섞었다고 경고합니다.
- `keepInputControlled`: 값이 `undefined` 면 `''`(checked 모드는 `false`)를 넘깁니다. `undefined` 를 넘기면 입력이 uncontrolled 로 바뀝니다.
- `valueReports`:
  - native `input`, `select` 는 `onChange` 로 알립니다. react-hook-form 은 change 이벤트를 직접 읽고(`readsNativeEvents: true`), TanStack Form 은 이벤트에서 꺼낸 `value` 나 `checked` 를 받습니다(`false`).
  - 컴포넌트는 `onValueChange`(checked 모드는 `onCheckedChange`)로 알립니다. 컴포넌트가 함께 넘기는 change 이벤트는 화면의 글자(`1,234`)를 담을 수 있어 값으로 쓰지 않습니다(`reportValueNotForwardedEvent`).
  - 한 편집이 두 콜백으로 와도 라이브러리에는 한 번만 갑니다(`reportOncePerEdit`).

### 알아둘 것

- 새 폼 라이브러리 bridge 도 이 네 함수로 `bindControl` 을 짭니다. 라이브러리마다 다른 것은 상태(`invalid`, `dirty`, `touched`, 오류 메시지)를 읽는 곳과 `readsNativeEvents` 뿐입니다.
- 이 파일은 폼 라이브러리를 import 하지 않습니다. 라이브러리는 각 entry(`/react-hook-form`, `/tanstack-form`)만 불러오는 optional peer 입니다.

## parts/form-value.tsx

native input 이 없는 컨트롤(버튼 trigger, listbox, 버튼으로 그린 선택지 묶음)을 FormData 와 브라우저 제약 검증에 넣는 컴포넌트입니다.

### 쓰는 곳

- 값(`name`)과 `required`: Select, ChipField, ColorField, ToggleGroup, [temporal-field](./temporal-field/README.md)
- 값만: Slider
- `required` 만: CheckboxGroup, FileField. 값은 각 Checkbox 와 `<input type="file">` 이 이미 FormData 에 넣습니다.

### 쓰는 법

```tsx
// components/form/select/root.tsx: selectStyle 의 root 슬롯은 ['relative', fieldTrigger.base]
<div ref={rootRef} data-select="" className={styles.root({ className: resolveState(className, state) })}>
  {triggers.length ? triggers : <SelectTrigger />}
  {clears}
  <FormValue
    name={name}
    form={form}
    value={s.selected}
    required={required && !readOnly}
    disabled={disabled}
    anchor={select.triggerRef}      // 제출이 막히면 포커스를 받을 컨트롤
  />
</div>

// components/form/checkbox-group/root.tsx: name 없이 required 만
<FormValue
  value={value}
  form={form}
  required={required && !readOnly}
  disabled={disabled}
  anchor={anchorRef}
/>
```

### 왜 이렇게

- 값은 숨은 input(`type="hidden"`)이 FormData 로 보냅니다. 값이 여럿이면 값마다 하나씩 그립니다.
- 숨은 input 은 제약 검증을 받지 않습니다. 그래서 `required` 는 이름 없는 두 번째 input(`data-form-value-validator`)이 맡습니다.
- 이 input 은 컨트롤을 투명하게 덮습니다(`absolute inset-0`). 브라우저는 필수 입력 말풍선을 이 input 에 붙이므로 말풍선이 컨트롤 위에 뜹니다.
- 브라우저가 말풍선을 보여 주려고 이 input 에 포커스를 주면 `passFocusToControlOnceTheBrowserHasReported` 가 다음 프레임에 포커스를 `anchor` 로 넘깁니다.
- 한 프레임 기다리는 까닭은 Firefox 입니다. Firefox 는 포커스를 준 뒤에 말풍선을 띄우고, 이 input 의 blur 로 말풍선을 닫습니다. 포커스 이벤트 안에서 바로 넘기면 blur 가 말풍선보다 먼저 일어나서 말풍선이 닫히지 않고 화면에 남습니다. 남은 말풍선은 그 자리의 클릭을 삼킵니다(`tests/date-field.test.tsx` 의 "after a blocked submit the page under the browser message still takes clicks"). 그래서 포커스는 제출 뒤 한 프레임 늦게 컨트롤에 옵니다. 테스트와 스토리는 `expect.element` 나 `waitFor` 로 기다립니다.
- `readOnly` 와 `disabled` 도 검증을 막습니다. 그래서 React 가 제어 input 에 요구하는 `onChange` 는 `readOnly` 대신 빈 함수(`readOnlyWouldBarValidation`)로 줍니다.
- 문구는 브라우저의 기본 "필수" 문구입니다. 브라우저가 사용자의 언어로 쓰므로 IDS 는 문구를 두지 않습니다. 앱 문구는 `Field.Error match="valueMissing"` 으로 씁니다.
- 빈 문자열은 값으로 치지 않습니다(`filled`). RULES.md 의 Forms 규칙대로 `FormValue` 는 빈 문자열을 제출하지 않습니다.

### 알아둘 것

- 컴포넌트의 `relative` 루트 안에 렌더합니다. 아니면 검증 input 이 가장 가까운 positioned 조상을 덮습니다.
- `name` 이 없으면 숨은 input 을 그리지 않습니다. 다른 input 이 이미 값을 보내는 컴포넌트는 `name` 을 빼고 씁니다.
- `disabled` 면 검증 input 을 그리지 않습니다.
- Field 는 `data-form-value-validator` 가 붙은 input 을 값 계산에서 빼고 유효성만 읽습니다(`components/form/field/lib/control-state.ts` 의 `mirrorsGuardedValue`). 속성 이름을 바꾸면 Field 쪽도 고칩니다. 테스트와 스토리도 이 속성으로 검증 input 을 찾습니다.

## lib/icon-label.ts

아이콘만 있는 컨트롤의 접근 가능한 이름(`aria-label`)을 아이콘 요소에서 찾는 함수들입니다. 이 함수들을 부르는 hook 은 [hooks/use-icon-label.ts](#hooksuse-icon-labelts) 입니다.

- `iconLabel(node)`: 이름과 그 출처(`element`, `displayName`, `function`)를 돌려줍니다.
- `humanizeIconName(name)`: 컴포넌트 이름을 읽을 수 있는 말로 바꿉니다.
- `hasName(props)`: 컨트롤이 이미 `aria-label`, `aria-labelledby`, `title` 을 가졌는지 봅니다.
- `warnFunctionNameLabel(component, label)`: 함수 이름에서 얻은 이름을 페이지에서 한 번 경고합니다.

### 쓰는 곳

- [hooks/use-icon-label.ts](#hooksuse-icon-labelts)

### 왜 이렇게

- 이름은 아이콘 요소의 `aria-label` 이나 `title`, 컴포넌트의 `displayName`, 함수 이름 순서로 찾습니다. 요소에서 못 찾으면 그 자식으로 내려가고, 글자는 건너뜁니다.
- 컴포넌트 이름은 읽을 수 있는 말로 바꿉니다(`humanizeIconName`). `ChevronDownIcon` 은 "Chevron down", `XMarkIcon` 은 "X mark", tabler 의 `IconPlus` 는 "Plus" 입니다.
- 함수 이름은 `UNMINIFIED_ICON_NAME`(`Icon` 으로 끝나는 PascalCase)에 맞을 때만 믿습니다. production minifier 는 함수 이름을 바꿉니다(Vite 기본 빌드에서 heroicons 의 `PlusIcon` 은 `jt` 같은 이름이 됩니다). 그래서 minify 된 빌드에서는 틀린 이름을 붙이는 대신 이름을 비워 둡니다.
- `displayName` 은 문자열 리터럴이라 minify 뒤에도 남습니다(lucide 는 `'Plus'` 를 넣습니다).
- 점이 든 `displayName` 은 아이콘 이름으로 쓰지 않습니다(`isIdsPartName`). IDS 파트는 Storybook 의 Show code 에 `<Avatar.Image>` 로 보이도록 `'Avatar.Image'` 같은 `displayName` 을 가집니다. 이 이름은 건너뛰고 함수 이름 규칙과 자식으로 넘어갑니다. 건너뛰지 않으면 `icon` 에 넣은 파트가 "Avatar.Image" 라는 이름을 붙입니다.
- `forwardRef` 는 함수를 `render` 에, `memo` 는 감싼 컴포넌트를 `type` 에 둡니다. `componentName` 은 둘을 두 단계까지 따라갑니다(`forwardRefRender`, `memoWrapped`).

### 알아둘 것

- heroicons 는 `displayName` 이 없어서 production 빌드에서는 함수 이름 경로로 이름을 얻지 못합니다. 개발 경고가 앱에 `aria-label` 을 요구하는 이유입니다.
- 규칙을 바꾸면 IconButton, IconToggle, FloatingButton 이 붙이는 이름이 함께 바뀝니다.

## hooks/use-icon-label.ts

아이콘만 있는 컨트롤의 접근 가능한 이름을 [lib/icon-label.ts](#libicon-labelts) 의 함수로 찾는 hook(`useInternalIconLabel`)입니다. 이름을 못 찾거나 함수 이름에서 찾으면 개발 빌드에서 경고합니다.

### 쓰는 곳

- IconButton, IconToggle: 늘 아이콘을 넘깁니다.
- FloatingButton: 라벨 글자가 없을 때만 아이콘을 넘깁니다(`iconOnly ? button.content : undefined`).

### 쓰는 법

```tsx
// components/action/icon-button/root.tsx
const glyph = icon ?? content;
const label = useInternalIconLabel('IconButton', glyph, rest, element?.props as object | undefined);

return render(
  { ...rest, 'aria-label': label ?? rest['aria-label'] /* ... */ },
  glyph,
);

// components/action/floating-button/hooks/use-floating-button.ts
const label = useInternalIconLabel(
  'FloatingButton',
  iconOnly ? button.content : undefined,       // 라벨이 보이면 찾을 이름이 없다
  rest,
  button.element?.props as object | undefined,
);
```

### 왜 이렇게

- `needsNoLabel`: 컨트롤이나 `asChild` 로 그리는 요소가 이미 이름(`aria-label`, `aria-labelledby`, `title`)을 가지면 찾지 않습니다(`hasName`). `icon` 이 `undefined` 면 지금은 아이콘만 있는 컨트롤이 아니라는 뜻(`notIconOnlyRightNow`)이라 찾지 않습니다.
- 함수 이름에서 얻은 이름은 개발 빌드에서는 되지만 minify 된 production 빌드에서는 조용히 사라집니다. 그래서 페이지에서 처음 한 번 경고합니다(`warnFunctionNameLabel`). 이름을 전혀 못 찾아도 개발 빌드에서 경고합니다.
- 경고는 effect 에서 냅니다. 렌더 중에 내면 Strict Mode 와 다시 그리기마다 경고가 거듭 찍힙니다.

### 알아둘 것

- 반환값이 `undefined` 면 컴포넌트는 `rest['aria-label']` 을 그대로 씁니다.
- 경고는 `isDevelopment` 로만 켭니다([utils/README](../utils/README.md#devts)).
- 바꾸면 IconButton, IconToggle, FloatingButton 의 이름과 경고가 함께 바뀝니다.

## surfaces/lib/icon-square.ts

아이콘만 있는 컨트롤을 높이와 폭이 같은 정사각형으로 만드는 클래스 조각입니다.

### 쓰는 곳

- IconButton, IconToggle: `base` 는 `controlSurface.base` 와 함께, `size` 는 `iconSquare.size`

### 쓰는 법

```tsx
// components/action/icon-button/style.ts
export const iconButtonStyle = tv({
  base: [controlSurface.base, iconSquare.base],
  variants: {
    variant: controlSurface.variant,
    colorScheme: controlSurface.colorScheme,
    size: iconSquare.size,
  },
});
```

### 왜 이렇게

- control surface 의 `base` 와 variant 는 쓰지만 `size` 는 쓰지 않습니다. `size` 의 가로 padding 과 아이콘 쪽 trim 이 정사각형을 깹니다.
- 크기를 주지 않은 svg 는 아이콘 크기(`[&_svg:not([class*='size-'])]:size-(--ids-size-icon-*)`)를 따르고, `size-*` 클래스를 가진 svg 는 그 크기를 지킵니다. control surface 와 같은 규칙입니다. `size` 없는 Spinner 는 크기 클래스가 없어 아이콘 크기가 됩니다.

### 알아둘 것

- IconButton 에 다른 아이콘 크기를 주는 컴포넌트(Chip 의 닫기, NumberField 의 step 버튼, Breadcrumb 의 생략)는 같은 `[&_svg:not([class*='size-'])]` 로 씁니다. `cn` 이 두 클래스를 하나로 합칩니다. `[&_svg]:size-*` 로 쓰면 합쳐지지 않고 specificity 도 낮아 듣지 않습니다.
- IconButton 을 감싼 요소가 안의 svg 크기를 정할 때도 이 specificity 를 넘어야 합니다. TextArea 의 tiny 막대는 `[&_button[aria-label]>svg:not([class*='size-'])]` 로 아이콘 버튼만 집습니다. 막대 전체를 높이면 Select 화살표와 Badge 아이콘까지 바뀝니다.

## lib/image-status.ts

`<img>` 를 불러오는 상태의 타입(`ImageStatus`: `loading`, `loaded`, `error`)과 hook 이 쓰는 함수입니다.

- `initialImageStatus(src)`: `src` 가 있으면 `loading`, 없으면 `error` 입니다.
- `settleSizelessImage(image, settle)`: 다 불러왔는데 폭이 0 인 이미지를 `decode()` 의 성공과 실패로 가립니다.

### 쓰는 곳

- [hooks/use-image-status.ts](#hooksuse-image-statusts), [hooks/use-image-settled-before-mount.ts](#hooksuse-image-settled-before-mountts)
- Avatar, Image: `ImageStatus` 타입

### 알아둘 것

- 크기를 적지 않은 SVG 는 불러와도 `naturalWidth` 가 0 일 수 있습니다. `decode()` 가 없는 브라우저에서는 `error` 로 봅니다.

## hooks/use-image-status.ts

`<img>` 를 불러오는 상태(`loading`, `loaded`, `error`)를 다루는 hook(`useInternalImageStatus(src, onStatusChange)`)입니다. 지금 `src` 의 상태와, 이미지가 상태를 알리는 `report(src, status)` 를 돌려줍니다. `src` 가 없으면 처음부터 `error` 입니다.

### 쓰는 곳

- Avatar: 루트
- Image: 사진 상자(`root.tsx` 의 `ImageFrame`). 깨진 `<img>` 는 빼고 `Image.Fallback` 이 `alt` 를 이름으로 가진 그림이 됩니다.

### 쓰는 법

```tsx
// components/data/avatar/root.tsx
const { status, report } = useInternalImageStatus(imageSrc || undefined, onStatusChange);

// components/data/avatar/parts/image.tsx
useInternalImageSettledBeforeMount(imageRef, current, report);

<img
  key={current}                                  // 새 src 는 새 요소
  ref={mergedRef}
  src={current}
  onLoad={() => report(current, 'loaded')}
  onError={() => report(current, 'error')}
/>;
```

### 왜 이렇게

- 상태는 `{ src, status }` 로 기억합니다. `src` 가 바뀐 렌더에서는 기억한 상태 대신 `loading` 을 씁니다. effect 로 되돌리지 않으므로 앞 이미지의 `loaded` 가 새 `src` 와 함께 그려지는 순간이 없습니다.
- `report` 는 지금 `src` 에서 온 알림만 받습니다(`currentSrc`). 늦게 끝난 앞 이미지의 `error` 가 새 이미지의 상태를 덮지 않습니다.
- `onStatusChange` 는 상태가 바뀐 뒤의 effect 에서 부릅니다. 최신 함수는 `useEffectEvent` 로 읽으므로 함수가 바뀌어도 다시 부르지 않습니다.

### 알아둘 것

- 쓰는 쪽은 `<img>` 에 `key={src}` 를 줍니다. 같은 요소의 `src` 만 바꾸면 새 이미지가 올 때까지 앞 이미지가 남습니다.
- 실패한 `<img>` 를 DOM 에서 빼고 무엇을 대신 그릴지는 쓰는 컴포넌트가 정합니다. Avatar 는 이니셜, Image 는 `Image.Fallback` 입니다.
- 상태의 규칙을 바꾸면 Avatar 와 Image 가 함께 바뀝니다. `tests/avatar.test.tsx` 와 `tests/image.test.tsx` 가 둘 다 확인합니다.

## hooks/use-image-settled-before-mount.ts

React 가 듣기 전에 이미 끝난 이미지를 마운트 때 읽어 `report` 로 넘기는 hook(`useInternalImageSettledBeforeMount(imageRef, src, report)`)입니다. `report` 는 [hooks/use-image-status.ts](#hooksuse-image-statusts) 가 돌려준 함수입니다.

### 쓰는 곳

- Avatar: `Avatar.Image`
- Image: 사진 상자(`root.tsx` 의 `ImageFrame`)

### 왜 이렇게

- 서버 HTML 의 `<img>` 는 hydration 전에 이미 다 불러왔을 수 있습니다. 그 `load` 는 React 가 듣기 전에 지나갔으므로, layout effect 에서 `complete` 와 `naturalWidth` 를 읽습니다. 캐시에서 바로 온 이미지도 같습니다.
- `complete` 인데 폭이 0 이면 [lib/image-status.ts](#libimage-statusts) 의 `settleSizelessImage` 로 가립니다.

### 알아둘 것

- 이 hook 이 없으면 hydration 전에 끝난 이미지는 `load` 가 다시 오지 않아 `loading` 에 머뭅니다.

## lib/keys.ts

위젯의 키 조작을 `@tanstack/react-hotkeys` 의 단축키 문자열(`Hotkey`)로 적은 키→동작 표 하나로 처리합니다.

- `keyHandler(map, options)`: React `onKeyDown` 에 넣는 `(event) => boolean` 을 돌려줍니다. 동작한 키면 `preventDefault()` 하고 `true` 입니다.
- `withModifiers(map, modifiers?)`: 표의 키마다 수식 키 조합을 모두 더합니다. 기본은 Control, Alt, Shift, Meta 전부입니다.
- `keyWithModifiers(key, modifiers?)`: 한 키의 수식 키 조합 목록(`Hotkey[]`)입니다.
- `isComposingKey(event)`: IME 로 글자를 조합하는 중의 키인지(`isComposing`, Safari 의 `keyCode 229`) 봅니다.

### 쓰는 곳

- 위젯의 키: Group 의 roving focus(ToggleGroup, Tabs), RadioGroup, Slider, NumberField, ColorPicker(영역, 입력), TimePicker(열), Select, ChipField(입력, 칩), Menu(명령 팔레트, 항목, 목록의 Tab), Accordion, Chip, ColorField, Alert, Toaster 영역의 Escape, Carousel([slides/](#slides) 의 `moveWithKeys`), Image 의 뷰어(←/→ 는 `dir` 로 뒤집고, `Home` `End`)
- [lib/pressable.ts](#libpressablets) 와 Button 의 Enter, Space
- [text-control](./text-control/README.md) 의 Escape, [temporal-field](./temporal-field/README.md) 의 입력과 trigger
- [overlay](./overlay/README.md) 의 레이어 스택: `keyWithModifiers('Escape')`, `isComposingKey`
- [zoom-pan](./zoom-pan/README.md): 확대한 그림을 옮기는 방향키. `+` `-` `0` 은 `event.key` 로 읽고 `isComposingKey` 만 씁니다.

### 쓰는 법

```ts
// components/form/slider/hooks/use-slider.ts
keyHandler(
  withModifiers({                       // Shift 는 큰 걸음, 다른 수식 키는 무시한다
    ArrowRight: moveTo(at + small),
    ArrowLeft: moveTo(at - small),
    Home: moveTo(min),
    End: moveTo(max),
  }),
  { dir: isRtl() ? 'rtl' : 'ltr' },     // rtl 이면 ArrowLeft 와 ArrowRight 의 동작을 바꾼다
)(event);

// components/data/accordion/hooks/use-accordion.ts: 수식 키가 눌리면 반응하지 않는다
keyHandler(mapValues(TRIGGER_MOVES, focusTrigger))(event);

// internal/temporal-field/hooks/use-temporal-field.ts: false 면 키를 브라우저에 남긴다
Escape: () => {
  if (draft === null || expanded) return false;
  dropDraft();
},
```

| 옵션                 | 동작                                                         |
| -------------------- | ------------------------------------------------------------ |
| `dir`                | `'rtl'` 이면 ArrowLeft 와 ArrowRight 의 동작을 맞바꾼다       |
| `evenIfPrevented`    | `defaultPrevented` 인 키도 처리한다. 기본은 건너뛴다          |
| `evenWhileComposing` | 조합 중의 키도 처리한다. 기본은 건너뛴다                      |

### 왜 이렇게

- 위젯마다 `event.key === …` 분기를 쓰면 조합 중 입력, `defaultPrevented`, RTL 검사가 곳마다 달라집니다. 앞단 검사를 한곳에 두고, 표는 키와 동작만 적습니다.
- 매칭은 `createMultiHotkeyHandler` 에 맡깁니다. 앱이 쓰는 단축키 문자열과 같은 문법이라 `Hotkey` 타입이 오타를 막습니다.
- `createMultiHotkeyHandler` 는 `preventDefault: false`, `stopPropagation: false` 로 씁니다. IDS 는 전파를 막지 않고, `preventDefault()` 는 동작한 때만 합니다. 동작이 `false` 를 돌려주면 동작하지 않은 것입니다.
- TanStack 은 수식 키를 정확히 맞춥니다. 수식 키와 상관없이 반응하던 키는 `withModifiers` 로 조합을 모두 적고, 수식 키가 눌리면 건너뛰던 키(roving, Accordion)는 맨 키만 적습니다.
- 단축키 문자열은 키를 누를 때 파싱합니다. 렌더마다 표를 새로 만들어도 파싱 비용이 들지 않습니다.

### 알아둘 것

- 글자 키(`,`, 숫자, typeahead)는 표에 넣지 않고 `event.key` 로 봅니다. TanStack 은 `event.key` 가 맞지 않으면 `event.code` 자리로도 맞춰서, 러시아어 자판의 `б`(Comma 자리)가 `,` 로, AZERTY 의 `&`(Digit1 자리)가 `1` 로 읽힙니다.
- 표의 첫 번째로 맞은 키 하나만 돕니다. 같은 키를 두 번 적지 않습니다.
- 조합 중 Escape 를 건너뛰어야 IME 가 조합을 취소하는 Escape 로 필드가 지워지거나 레이어가 닫히지 않습니다. `evenWhileComposing` 은 Button 의 비활성 차단, 메뉴의 Tab 처럼 전에도 검사하지 않던 곳에만 씁니다.

## lib/intl-words.ts

문구 카탈로그에 두지 않는 낱말을 Intl 로 만드는 순수 함수 `intlWords(locale)` 입니다. 컴포넌트는 `translate.ts` 의 `useInternalIntlWords(locale?)` 로 읽습니다.

### 쓰는 곳

- Calendar(`day-picker-locale.ts`), Scheduler, TimePicker, ColorPicker, Image, DataTable, Splitter, `resize-handle/`, `slides/`, TextArea, Editor 의 글자 수, Select 의 `+3`

### 쓰는 법

```ts
const words = useInternalIntlWords(locale);
words.relative(0, 'day');          // '오늘', 'today'
words.relative(1, 'month');        // '다음 달', 'next month'
words.relative(-3, 'day', 'always'); // '3일 전', '3 days ago'
words.field('hour');               // '시', 'hour'
words.percent(42);                 // '42%'
words.signed(3);                   // '+3'
words.ratio(1200, 2000);           // '1,200 / 2,000'
```

### 왜 이렇게

- 이 낱말은 언어마다 Intl 이 이미 알고 있습니다. 카탈로그에 두면 앱이 언어를 하나 더할 때마다 다시 번역해야 하고, 번역이 locale 의 숫자, 날짜 형식과 어긋날 수 있습니다.
- `day` 단위의 이전, 다음은 `numeric: 'always'` 로 씁니다. `'auto'` 는 `내일`, `어제` 를 돌려주는데, 보고 있는 날이 오늘이 아니면 틀린 말입니다.
- formatter 는 locale 과 옵션마다 한 번 만들어 둡니다(`memoize`).

### 알아둘 것

- 영어 `DisplayNames` 는 소문자를 돌려줍니다(`hour`). 화면에 보이는 칸 이름은 컴포넌트가 첫 글자만 locale 대문자로 바꿉니다.
- `px` 은 Intl 의 단위가 아니라서 `pixels` 는 숫자 뒤에 `px` 을 붙입니다.

## locale.ts

앱이 `IdsProvider` 에 주는 locale 객체의 타입과 `defineIdsLocale` 입니다. 타입과 항등 함수뿐이라 서버에서도 읽습니다.

### 쓰는 곳

- `IdsProvider`, `IdsProvider.Scope` 의 `locale` prop, `LanguageContext`
- `messages.ts` 의 `formatLocaleMessage`, `date-locale.ts` 의 `warnWhenTagLeavesLanguage`
- `src/locales/ko.ts`, `src/locales/en.ts` (codegen), `src/index.ts`

### 쓰는 법

```ts
const fr = defineIdsLocale({ language: 'fr', tag: 'fr-FR', messages: frMessages satisfies IdsMessages });
const ca = defineIdsLocale({ language: 'fr', tag: 'fr-CA', messages: { common: { close: 'Fermer' } }, base: fr });
```

### 왜 이렇게

- `IdsMessages` 는 `messages-catalog.ts` 의 모양을 따라 만든 타입입니다. 인자가 없는 문구는 `string`, 인자가 있는 문구는 `string` 이나 `(values) => string` 이고, 인자 타입은 `message-arguments.ts` 에서 읽습니다.
- 전체 문구는 `FullLocale`, 일부 문구는 `base` 가 필수인 `PartialLocale` 입니다. 일부만 준 locale 이 한국어로 몰래 돌아가지 않게, 나머지를 읽을 곳을 타입이 요구합니다.
- `tag` 는 `language` 이거나 `language-` 로 시작합니다. `NoInfer` 라서 `language` 만 타입 인자를 정하고, 다른 언어의 태그는 컴파일 오류입니다.
- `defineIdsLocale` 은 받은 객체를 그대로 돌려줍니다. 타입을 확인하고 `language` 를 리터럴로 좁히는 일만 합니다.

### 알아둘 것

- 문구가 늘면 `IdsMessages` 가 넓어져서 앱의 전체 locale 이 타입 오류가 납니다. 의도한 동작입니다.
- `FullLocale`, `PartialLocale` 은 `src/locales/*.d.ts` 가 가리켜야 해서 이 모듈에서 내보냅니다. `src/index.ts` 는 `IdsLocale` 만 내보냅니다.

## lib/list-styles.ts

팝업 안 목록(listbox)의 클래스 조각 `listStyles` 입니다. 옵션, 선택 체크, 스크롤 목록과 그 ScrollArea, 그룹 머리, 구분선, 빈 목록 문구, 목록 위 검색 줄이 있습니다.

### 쓰는 곳

- Select 의 `listArea`, `listbox`, `item`, `indicator`, `groupHeading`, `separator`, `empty` 슬롯
- ChipField 의 제안 목록(`listArea`, `listbox`, ...)
- Menu 의 `item`, `indicator`, `label`, `separator` 슬롯과 명령 팔레트의 `listArea`, `list`, `empty` 슬롯
- [field-popup](./field-popup/README.md) 의 `FieldPopupSearch`(`searchRoot`, `search`)

### 쓰는 법

```ts
// components/form/select/style.ts
slots: {
  listArea: listStyles.listArea,
  listbox: listStyles.list,
  item: listStyles.option,
  indicator: listStyles.indicator,
  groupHeading: listStyles.heading,
  separator: listStyles.separator,
  empty: [listStyles.empty, 'not-data-empty:sr-only'],
},
```

### 왜 이렇게

- 고른 옵션(`data-selected`, Menu 는 `data-checked`)은 배경 없이 끝의 체크나 점만 `text-primary` 입니다(shadcn/ui 방식). 목록에서 배경은 가리킨 옵션 하나에만 깔립니다. 고른 옵션에도 primary 배경을 깔면 여러 개를 고른 목록이 primary 로 덮여, 가리킨 옵션보다 고른 옵션이 더 크게 보입니다.
- 옵션에는 누르는 상태가 없어 강조가 한 단계뿐입니다. Menu 에서 하위 메뉴가 열린 항목(`data-popup-open`)도 `state-hover` 라, 포인터가 하위 메뉴로 옮겨 가도 강조가 남습니다(`overlay/menu/style.ts`).
- 층은 글자색으로 덮으므로 팝업 배경이 무엇이든 같은 세기로 보입니다.
- 옵션은 체크가 없어도 끝 padding(`pe-8`)을 비워 둡니다. 체크가 나타날 때 라벨이 밀리지 않습니다.
- `list` 는 옵션의 스크롤 컨테이너입니다. 키보드 이동이 팝업이 아니라 이 목록을 스크롤합니다. `relative` 라 옵션의 offset parent 입니다(`offsetParentOfOptions`). field-popup 의 `revealPopupOption` 이 옵션 위치를 `offsetTop` 으로 읽습니다.
- `listArea` 는 목록을 감싸는 `ScrollArea` 의 root 이고, `list` 는 `ScrollArea.Viewport asChild` 로 listbox 자신이 스크롤 요소가 됩니다. 옵션과 listbox 사이에 요소가 끼지 않아 위의 offset parent 와 `scrollTop` 이 그대로입니다.
- `listArea` 가 팝업 padding 안으로 들어가서(`-mx-1`, `list` 의 `px-1`) 전체 폭 구분선이 잘리지 않고, 막대가 팝업 테두리 쪽 가장자리에 섭니다.
- `listArea` 는 `rounded-[inherit]` 로 팝업의 모서리(14px)를 받습니다. ScrollArea 는 root 의 반지름으로 막대 끝을 물리므로, 이것이 없으면 목록이 팝업 맨 위에 붙을 때 막대 끝이 팝업 모서리 곡선에 걸칩니다.
- `separator` 는 Divider 에 주는 클래스입니다. 목록 padding 안으로 들어가므로 Divider 자신의 전체 폭을 쓰면 한쪽 끝이 모자랍니다. 폭은 stretch 에 맡깁니다(`w-auto`).
- `searchRoot` 는 shadcn/ui 의 command input 같은 검색 줄입니다. ghost TextField 에 상자 대신 아래 선을 긋고, 캐럿이 포커스를 보여 주므로 ring 을 끕니다(`ringOffSinceCaretShowsFocus`). `focus-ring` 이 input 의 포커스로 ring 을 칠하므로 `!` 로 강제합니다. 팝업 padding 까지 채우도록 폭을 고정하지 않습니다.

### 알아둘 것

- `cn('...')` 값의 객체일 뿐입니다. 각 컴포넌트가 자기 `tv({ slots })` 에 넣으므로, 키를 더하면 쓰는 쪽의 슬롯에도 더합니다.
- `listArea` 의 `-mx-1` 과 `separator` 의 `-mx-1` 은 팝업의 `concentric-p-1` 에 맞춘 값입니다. 팝업 padding 을 바꾸면 함께 바꿉니다.
- listbox 는 스스로 포커스를 다루는 역할이라 ScrollArea 가 Tab 멈춤을 주지 않습니다. `role` 을 바꾸면 목록이 Tab 순서에 들어올 수 있습니다.

## messages.ts

컴포넌트가 스스로 그리는 문구(라벨, placeholder, 검증 문구, 스크린 리더 안내)의 한국어 기본값, 그 키의 타입, 기본값을 채우는 함수입니다.

### 쓰는 곳

- [translate.ts](#translatets): provider 에 locale 이 있으면 `formatLocaleMessage`, 없으면 `formatDefaultMessage` 로 문구를 채웁니다.
- [date-locale.ts](#date-localets): `DEFAULT_LOCALE`(`'ko-KR'`).
- `src/index.ts`: 앱이 쓰는 `IdsMessageKey`, `IdsMessageValues` 타입.
- `messages-catalog.ts`, Editor 의 `messages-catalog.ts`, `message-arguments.ts`, `src/locales/*.ts` 는 `packages/core/messages/<lang>.json` 에서 `pnpm codegen` 이 씁니다.

### 쓰는 법

```ts
export const messages = {
  common: { close: '닫기', removeItem: '{label} 삭제' },
  rating: { valueLabel: '{max}점 만점에 {value}점' },
} as const;

type IdsMessageKey = 'common.close' | 'common.removeItem' | 'rating.valueLabel';

formatDefaultMessage('common.removeItem', { label: '사과' }); // '사과 삭제'
```

### 왜 이렇게

- 기본값은 컴포넌트 이름 아래에 중첩한 객체입니다. 키는 점으로 이은 경로(`'calendar.previousMonth'`)이고, `IdsMessageKey` 는 그 잎 경로들의 union 타입입니다. 앱의 locale 객체 `messages` 도 같은 모양이라, 앱이 i18n 라이브러리의 `ids` 묶음을 그대로 넘길 수 있습니다.
- 그룹과 키는 알파벳 순서입니다. 모든 locale 도 같은 순서라 diff 가 읽기 쉽습니다(`tests/messages.test.ts` 가 확인).
- core 의 원본은 숫자 인자를 `{count, number}` 로 적습니다. codegen 은 런타임 문자열에서 `, number` 를 지우고 인자 타입을 `message-arguments.ts` 로 씁니다. `IdsMessages` 는 그 표로 인자 타입을 정합니다.
- 숫자 인자는 채울 때 locale 의 태그로 씁니다(`numbersIn(tag)`). 인자가 숫자인지는 값의 타입으로 압니다.
- 문구 값이 함수면 인자를 그대로 넘기고 그 결과를 씁니다. 숫자는 앱이 씁니다.
- 런타임 값은 `{name}` 자리만 쓰는 문자열입니다. 영어도 복수형 없이 읽히게 썼습니다(`'{count} selected'`). 한국어 조사가 붙는 자리는 문장을 바꿔 조사가 필요 없게 썼습니다(`'옮겼습니다: {item}'`).
- 여러 컴포넌트가 같은 말을 쓰면 `common.*` 하나를 씁니다(`common.close`, `common.clear`, `common.drag.start`). 컴포넌트 이름이 붙은 그룹은 그 컴포넌트만 쓰는 말입니다.
- 화면에 보이는 글(placeholder, 빈 결과, 검증 문구, 버튼 글)은 카탈로그에 없습니다. 앱이 part 의 children 이나 `placeholder` 로 씁니다. 카탈로그에는 IDS 가 스스로 그리는 컨트롤의 이름과 스크린 리더 안내만 있습니다.
- Intl 이 만드는 낱말(오늘, 다음 달, 시, 분, `42%`)은 카탈로그에 없고 [lib/intl-words.ts](#libintl-wordsts) 가 만듭니다.
- Editor 의 문구(`editor.*`)는 공용 `messages-catalog.ts` 에 없고 `components/form/editor/messages-catalog.ts` 의 `editorMessages` 에 있습니다. 공용 카탈로그는 문구를 쓰는 모든 컴포넌트가 싣기 때문에, Editor 만 쓰는 문구 3 kB 가 Button, Dialog 의 import 에도 실리지 않게 나눴습니다. Editor 의 컴포넌트는 `useInternalTranslate(editorMessages)` 로 읽습니다. `IdsMessageKey` 는 두 카탈로그의 키를 모두 담습니다.
- 복수형과 select 를 쓰지 않아서 IDS 는 ICU 포맷터(`@internationalized/message`, gzip 12.7 kB)를 싣지 않고, `formatDefaultMessage` 가 `{name}` 을 값으로 바꿉니다. 숫자는 `ko-KR` 로 자릿수를 묶습니다(`1,200`). codegen 이 원본의 인자를 `{name}` 과 `{name, number}` 로만 받고, `tests/messages.test.ts` 가 모든 locale 의 인자가 타입과 같은지 확인합니다.

### 알아둘 것

- 새 문구는 `packages/core/messages/ko.json`의 컴포넌트 그룹 아래 알파벳 자리에 넣고, `packages/core/messages/en.json`의 같은 자리에 영어를 씁니다. `pnpm codegen`이 `messages-catalog.ts`, `message-arguments.ts`, `src/locales/<language>.ts`를 생성합니다. 언어 사이에 키나 인자가 다르면 codegen 이 실패합니다. 키를 코드에서 문자열 그대로 쓰거나(`t('dialog.close')`) 같은 그룹의 template literal(`` t(`kbd.${label}`) ``)로 써야 "쓰지 않는 키" 테스트를 통과합니다.
- 한 entry 만 쓰는 큰 문구 묶음은 Editor 처럼 따로 생성할 수 있습니다. `packages/core/config/messages.json` 의 `ownCatalogs` 에 그룹을 적으면 codegen 이 그 그룹을 공용 카탈로그에서 빼서 `targets.json` 의 출력 자리에 씁니다. `IdsMessageCatalog` 타입과 `src/locales/<language>.ts` 는 두 카탈로그를 모두 담습니다. 카탈로그를 넘기지 않은 `useInternalTranslate()` 로 그 그룹의 키를 읽으면 `defaultMessage` 가 오류를 던집니다.
- 문구를 컴포넌트 안에 한국어 문자열로 직접 쓰지 않습니다. 컴포넌트 코드에 한국어 문자열이 있으면 `tests/messages.test.ts` 가 실패합니다.
- 개발 경고(`[IDS] ...`)는 영어로 두고 여기에 넣지 않습니다. 사용자가 보는 문구만 넣습니다.

## lib/motion.ts

JS 로 움직임을 재생하는 코드(Web Animations)가 CSS 의 움직임 규칙을 따르게 하는 함수와 상수입니다.

- `prefersReducedMotion(element)`: 그 요소의 창에서 `(prefers-reduced-motion: reduce)` 가 켜졌는가
- `motionDuration(element, 'fast' | 'normal' | 'slow')`: `--ids-motion-*` 토큰을 ms 숫자로 읽는다
- `SHEET_EASING`: Drawer 의 시트가 쓰는 곡선(`cubic-bezier(0.32, 0.72, 0, 1)`)

### 쓰는 곳

- [zoom-pan](./zoom-pan/README.md): 확대와 이동의 애니메이션, 관성
- Image 의 여닫는 효과(`components/data/image/lib/flip.ts`): 썸네일에서 커지고 돌아가는 움직임, 움직임을 줄였을 때의 페이드

### 쓰는 법

```ts
// internal/zoom-pan/lib/engine.ts
if (prefersReducedMotion(content)) return; // 목표에 바로 둔다
content.animate(keyframes, { duration: motionDuration(content, 'normal'), easing: SHEET_EASING });
```

### 왜 이렇게

- CSS transition 은 `motion-reduce:` 변형과 `duration-(--ids-motion-*)` 로 규칙을 따르지만, `element.animate()` 는 CSS 를 거치지 않습니다. 그래서 같은 설정과 같은 토큰을 JS 에서 읽습니다.
- 토큰은 요소의 계산된 스타일에서 읽습니다. 앱이 `--ids-motion-*` 를 바꾸면 JS 애니메이션도 따라갑니다. CSS 패키지를 불러오지 않은 곳에서는 토큰의 기본값(150, 250, 400ms)을 씁니다.
- 설정은 부를 때마다 읽습니다. 열려 있는 동안 사용자가 설정을 바꿔도 다음 움직임부터 따릅니다.

## lib/paragraph.ts

`<p>` 안에 HTML 파서가 그 `<p>` 를 닫게 하는 블록 요소가 있는지 찾는 함수(`blockInsideParagraph`)입니다. 요소가 `<p>` 가 아니면 `null` 입니다.

### 쓰는 곳

- [hooks/use-paragraph-ref.ts](#hooksuse-paragraph-refts)

### 왜 이렇게

- 찾는 태그(`CLOSES_A_PARAGRAPH`)는 HTML 파서가 열린 `<p>` 를 닫는 태그 목록입니다. `<span>`, `<a>`, `<strong>` 처럼 문장 안에 들어가는 요소는 찾지 않습니다.

### 알아둘 것

- 목록을 바꾸면 Card, Item, Empty, Alert, Field 의 Description 이 경고하는 경우가 함께 바뀝니다.

## hooks/use-paragraph-ref.ts

`<p>` 로 그리는 Description 파트가 쓰는 hook(`useInternalParagraphRef`)입니다. 사용자의 `ref` 와 합친 ref 를 돌려주고, 개발 빌드에서 그 `<p>` 안에 블록 요소가 있으면 한 번 경고합니다.

### 쓰는 곳

- Card.Description, Item.Description, Empty.Description, Alert.Description, Field.Description, Questionnaire 의 설명

### 쓰는 법

```tsx
// components/data/card/parts/description.tsx
export function CardDescription({ asChild, className, ref, ...props }: CardDescriptionProps) {
  const paragraphRef = useInternalParagraphRef('Card.Description', ref);
  const Root = asChild === true ? Slot : 'p';
  return <Root {...props} ref={paragraphRef} /* ... */ />;
}
```

### 왜 이렇게

- `<p>` 는 블록 요소를 담지 못합니다. 서버 HTML 을 읽는 브라우저는 `<div>` 같은 태그에서 `<p>` 를 닫아 버려, 클라이언트가 만든 트리와 어긋나고 hydration 이 깨집니다. 클라이언트에서만 그리면 DOM 에는 그대로 들어가 조용히 넘어가므로, 개발 빌드에서 먼저 알립니다.
- 블록 요소는 [lib/paragraph.ts](#libparagraphts) 의 `blockInsideParagraph` 로 찾습니다.
- 검사는 렌더마다 effect 에서 DOM 을 봅니다. 컴포넌트가 그리는 `<div>` 도 찾으려면 React 요소가 아니라 그려진 결과를 봐야 합니다. 경고는 요소마다 한 번입니다.
- `asChild` 로 다른 태그를 넣으면 그 요소가 `<p>` 가 아니라 검사하지 않습니다. `asChild` 로 넣은 `<p>` 는 검사합니다.

### 알아둘 것

- 경고는 `isDevelopment` 로만 켭니다([utils/README](../utils/README.md#devts)).
- 돌려주는 ref 는 `ref` 가 바뀔 때만 새로 만듭니다. 렌더마다 새 함수를 주면 React 가 ref 를 떼었다 다시 붙입니다.

## lib/pressable.ts

클릭이 누르는 표면 안의 다른 컨트롤에서 시작했는지 보는 함수(`isFromNestedControl`)입니다.

### 쓰는 곳

- [hooks/use-pressable.ts](#hooksuse-pressablets): 표면이 button 일 때의 클릭
- [hooks/use-surface.ts](#hooksuse-surfacets): Title 이 버튼인 표면의 클릭

### 왜 이렇게

- `NESTED_CONTROL` 은 사용자가 따로 조작하는 요소입니다(링크, 버튼, 폼 요소, `role="checkbox"` 같은 위젯 역할, 크기 조절 핸들(`data-resize-handle`), `tabindex` 가 -1 이 아닌 요소). 여기서 시작한 클릭은 그 요소의 것입니다. 이 검사가 없으면 행 안의 버튼을 눌렀을 때 행의 동작도 같이 돕니다. 크기 조절 손잡이는 끌고 놓아도 `click` 이 나서, 이 검사가 없으면 카드 안의 손잡이를 끌 때마다 카드가 눌립니다.
- 표면의 Title 버튼(`data-surface-trigger`, [parts/surface-trigger.tsx](#partssurface-triggertsx))은 안쪽 컨트롤로 치지 않습니다. 그 버튼의 클릭이 곧 표면을 누른 것입니다.

### 알아둘 것

- `NESTED_CONTROL` 에 없는 역할의 요소는 행의 클릭을 막지 못합니다. 새 역할의 컨트롤을 행 안에 두면 목록에 더합니다.

## hooks/use-pressable.ts

`div` 같은 요소가 `button` 처럼 Enter 와 Space 로 눌리게 하는 hook(`useInternalPressable`)입니다. 안쪽 컨트롤에서 시작한 클릭은 [lib/pressable.ts](#libpressablets) 의 `isFromNestedControl` 로 거릅니다.

### 쓰는 곳

- [hooks/use-surface.ts](#hooksuse-surfacets) 의 `useInternalSurface`: 누를 수 있는 Card, Item
- Button: `asChild` 자식이 `button` 도 `a` 도 아닌 HTML 요소일 때(`kind === 'element'`)

### 쓰는 법

```ts
// components/action/button/hooks/use-button.ts
const press = useInternalPressable<HTMLElement>({
  enabled: kind === 'element',          // <Button asChild><div /></Button>
  disabled: softDisabled,
  onClick: softDisabled ? blockActivation : onClick,
  onKeyDown,
  onKeyUp: handlers.onKeyUp,
  onBlur: handlers.onBlur,
});
```

### 왜 이렇게

- 카드나 목록 행은 `div` 입니다. `<button>` 은 제목, 블록 요소, 다른 컨트롤을 담을 수 없습니다. 그래서 브라우저가 button 에 해 주는 일을 `div` 에서 대신합니다. `role="button"` 과 `tabIndex={0}` 을 붙이고, disabled 면 `aria-disabled` 를 붙이고 Tab 순서에서 뺍니다.

| 입력                        | 동작                                                 |
| --------------------------- | ---------------------------------------------------- |
| Enter keydown               | 바로 누른다. 누르고 있으면 반복한다                  |
| Space keydown               | 페이지 스크롤만 막는다                               |
| Space keyup                 | 누른다. keydown 뒤에 포커스가 떠났으면 누르지 않는다 |
| 안쪽 컨트롤에서 시작한 클릭 | `onClick` 을 부르지 않는다                           |

- 키는 `event.target === event.currentTarget` 일 때만 처리합니다. 안쪽 컨트롤에 포커스가 있을 때 누른 키는 그 컨트롤의 것입니다.
- 호출한 쪽의 `onKeyDown` 을 먼저 부르고, 거기서 `preventDefault()` 하면 누르지 않습니다.

### 알아둘 것

- `enabled` 가 `false` 면 받은 핸들러를 그대로 돌려주고 `role` 도 붙이지 않습니다. `asChild` 로 링크를 그리는 Card 는 링크의 동작을 그대로 씁니다.
- 바꾸면 Button 의 `asChild` 요소와 누를 수 있는 Card, Item 의 키 동작이 함께 바뀝니다.

## lib/search-text.ts

검색어로 항목을 거르는 글자 비교입니다. React 자식에서 글자를 뽑는 `textOf`, 비교용으로 글자를 고르는 `normalizeText`, 들어 있는지 보는 `matchesSearch`, 맞은 구간을 찾는 `matchRanges` 와 그 구간으로 글을 나누는 `searchChunks` 가 있습니다.

### 쓰는 곳

- Select: `select-options.ts` 의 `collectOptions`(`textOf`), `matchesQuery`, `typeaheadIndex`
- ChipField: `chip-values.ts` 의 같은 값 판정(`normalizeText`), 제안 거르기(Select 의 `matchesQuery`)
- Menu: 명령 팔레트 항목의 거르기(`use-command.ts` 의 `useInternalCommandOption`)
- Highlight: 맞은 부분을 `<mark>` 로 나누기(`searchChunks`, `textOf`)

### 쓰는 법

```ts
// components/overlay/menu/hooks/use-command.ts
const visible = matchesSearch(textValue ?? textOf(children), palette.query);

// components/form/select/lib/select-options.ts
export const matchesQuery = (option, query) => matchesSearch(option.search, query);

// components/typography/highlight/root.tsx
searchChunks('Café ＧＩＳＴ', ['cafe', 'gist']);
// [{ text: 'Café', match: true }, { text: ' ', match: false }, { text: 'ＧＩＳＴ', match: true }]
```

### 왜 이렇게

- `NFD` 로 나눠 결합 악센트(`U+0300`–`U+036F`)를 지운 뒤 `NFKC` 로 다시 묶습니다. `é` 는 `e` 가 되고, 전각 `Ａ` 는 `A` 가 되고, 한글 음절은 다시 음절로 돌아와 그대로 비교됩니다.
- 대소문자는 `toLocaleLowerCase` 로 맞춥니다.
- 빈 검색어(공백만 포함)는 모두와 맞습니다.
- `matchRanges` 는 글을 grapheme 마다 `normalizeText` 로 접고, 접은 글자마다 원래 grapheme 의 위치를 적어 둡니다. 접은 글에서 찾은 구간을 그 위치로 되돌리므로, 길이가 바뀌는 접기(`ﬁ` → `fi`, `é` 를 `e` + 결합 악센트로 적은 글)에서도 구간이 원래 글자 경계에 떨어집니다.
- 찾기는 `indexOf` 라 정규식 기호를 글자로 다룹니다. 한 칸씩 밀며 찾고, 겹치거나 맞닿은 구간은 하나로 합칩니다.
- grapheme 은 `Intl.Segmenter` 로 나누고, 없는 환경에서는 코드 포인트로 나눕니다.

### 알아둘 것

- `textOf` 는 React 트리의 문자열 자식만 읽습니다. 글자를 스스로 그리는 컴포넌트 안의 글자는 보지 못하므로, 그런 항목은 `textValue`(Menu), `label`/`searchValue`(Select)를 받습니다.
- 한글 자모 하나(`ㅅ`)는 음절(`설`)의 일부로 맞지 않습니다. 초성 검색은 하지 않습니다.
- 비교를 바꾸면 Select, ChipField, Menu 의 거르기, ChipField 의 중복 판정, Highlight 의 칠하기가 함께 바뀝니다. `tests/search-text.test.ts` 는 `matchRanges` 가 `matchesSearch` 와 같은 판정을 내는지 봅니다.
- `searchChunks` 의 조각을 이어 붙이면 언제나 받은 글과 같습니다. 서버와 클라이언트가 같은 HTML 을 내려면 이 함수는 순수해야 합니다.

## surfaces/lib/segment-surface.ts

`bg-neutral-soft` 트랙 위에 고른 칸을 `bg-segment` 카드로 띄우는 클래스 조각입니다. 값을 고르는 SegmentedControl 과 패널을 오가는 segmented Tabs 가 함께 읽어서 두 컴포넌트가 늘 같은 모양입니다.

### 쓰는 곳

- SegmentedControl: 루트(`<fieldset>`)에 `track`, 칸(`<label>`)에 `segment` 와 `height`
- Tabs: `variant="segmented"` 일 때 `Tabs.List` 에 `track`, `Tabs.Trigger` 에 `segment` 와 `height`

### 쓰는 법

```tsx
// components/navigation/tabs/style.ts
segmented: {
  list: segmentSurface.track,
  trigger: [segmentSurface.segment, 'not-aria-selected:data-hovered:text-neutral'],
},
{ variant: 'segmented', size: 'tiny', class: { trigger: segmentSurface.height.tiny } },
```

### 왜 이렇게

- 고른 칸은 `data-selected` 로 찾습니다. SegmentedControl Item 과 Tabs Trigger 가 둘 다 고른 칸에 `data-selected` 를 붙이므로 `aria-selected` 와 `data-state=checked` 를 따로 쓰지 않아도 됩니다.
- 칸은 컨트롤 높이에서 8px 낮고, 트랙의 `concentric-p-1` 이 4px 씩 둘러 트랙이 다른 컨트롤과 같은 높이가 됩니다. 칸 높이나 트랙 padding 한쪽만 바꾸면 Field 안에서 옆 컨트롤과 높이가 어긋납니다.
- 고르지 않은 칸의 hover 와 press 는 state layer 만 얹고 글자색은 그대로입니다. Tabs 의 기본 trigger 는 hover 에 글자를 진하게 하므로 segmented 가 `text-neutral` 로 되돌립니다.
- `bg-segment` 는 밝은 모드에서 페이지색, 어두운 모드에서 트랙보다 한 단계 밝은 `bg-neutral` 입니다. 어두운 모드에서 페이지색이면 칸이 트랙보다 어두워져 눌린 홈처럼 보입니다.

## surfaces/lib/slider-surface.ts

슬라이더 트랙의 가장자리와 thumb 모양을 정하는 클래스 조각입니다. ColorPicker 의 색 영역은 두 방향으로 움직이는 슬라이더라서 같은 모양을 씁니다.

### 쓰는 곳

- Slider: 트랙과 채운 구간에 `edge`, thumb 에 `thumb`
- ColorPicker: 색 영역에 `edge`, 영역의 thumb 에 `thumb`. 색조와 투명도 슬라이더는 Slider 그대로입니다.

### 쓰는 법

```tsx
// components/form/slider/style.ts
track: [sliderSurface.edge, 'relative rounded-full bg-neutral-soft'],
thumb: [
  sliderSurface.thumb,
  'group/thumb absolute block size-(--slider-thumb)',
  'bg-primary-solid group-data-invalid/slider:bg-danger-solid',
],
```

### 왜 이렇게

- `thumb` 은 채움색을 정하지 않습니다. Slider 는 primary(invalid 면 danger)로, ColorPicker 는 고른 색으로 채웁니다(inline `backgroundColor`).
- 흰 2px 테두리와 어두운 1px 그림자 테두리가 thumb 을 어떤 트랙 위에서도 떼어 보이게 합니다. 무지개, 체커보드, 채운 구간 위에서 모두 보여야 해서 light 와 dark 모드 모두 흰색입니다.
- `edge` 는 `inset-ring` 이라 크기를 바꾸지 않고 트랙의 그라데이션 위에 그려집니다. 채운 구간은 트랙의 가장자리를 덮으므로 Slider 는 채운 구간에도 `edge` 를 줍니다.

### 알아둘 것

- thumb 의 포커스 링(`focus-ring`)은 이 그림자와 함께 그려집니다. thumb 에 `shadow-*` 를 따로 주면 이 그림자를 덮어 테두리가 사라집니다.

## slides/

여러 장을 한 줄에 놓고 넘기는 엔진입니다. [Embla Carousel](https://www.embla-carousel.com/) 8.6 을 이 폴더 한곳에서 감싸고, 모양과 문구와 접근성은 IDS 가 씁니다.

| 파일            | 내용                                                                                  |
| --------------- | ------------------------------------------------------------------------------------- |
| `use-slides.ts` | `useInternalSlides`: Embla 설정, 멈춘 자리(`value`), 트랙과 장의 props, 끌기 허락과 취소      |
| `slide-keys.ts` | `moveWithKeys`: 방향키, `Home`, `End` 로 자리를 옮긴다. 쓰는 쪽이 붙일 때만 동작한다  |
| `announcer.tsx` | `SlidesAnnouncer`: "5장 중 2번째" 알림 영역과, 원하면 보이는 "2 / 5" 카운터           |
| `layout.ts`     | 뷰포트, 트랙, 장의 클래스(`slidesLayout`)와 엔진이 붙기 전의 추정(`estimateSlides`)   |

### 쓰는 곳

- Carousel: 모두. `root.tsx` 가 `useInternalSlides`, `moveWithKeys`, `SlidesAnnouncer` 를, `style.ts` 가 `slidesLayout` 을 씁니다.
- Image 의 뷰어(`components/data/image/parts/viewer-layer.tsx`): 전체 화면 레이어 안에서 `useInternalSlides`, `SlidesAnnouncer`, `slidesLayout` 의 `track` 과 `slide`. 영역은 `slidesLayout.viewport` 대신 `overflow-x-clip overflow-y-visible` 이라, 확대한 사진이 위의 설명과 아래 도구 막대 쪽으로 넘쳐 보입니다(`overflow-hidden` 이면 그 경계에서 잘린다). "2 / 6" 은 `Image.Viewer.Counter` 가 그리므로 `counter` 를 켜지 않습니다. 확대 중에는 방향키가 사진을 옮기므로 키는 자기 `keyHandler` 로 받고 `moveWithKeys` 를 싣지 않습니다. 확대 중에는 `watchDrag` 가 끌기를 막고, 두 번째 손가락이 닿거나 아래로 쓸기 시작하면 `cancelDrag()` 로 끌던 트랙을 돌려놓습니다.

### 쓰는 법

```tsx
const slides = useInternalSlides({
  slideCount: images.length,                     // 서버와 첫 렌더의 장 수. 엔진이 붙으면 트랙의 자식 수
  value, defaultValue, onValueChange,            // 멈춘 자리(스냅) 번호. 0부터
  orientation: 'horizontal',                     // 'vertical'
  direction,                                     // 'ltr' | 'rtl'. 생략하면 뷰포트의 CSS direction
  align: 'start', loop, dragFree, slidesPerView: 1, slidesToScroll: 1,
  watchDrag: (api, event) => !isZoomed(),        // mousedown, touchstart 때 끌기를 허락할지
  plugins,                                       // Embla 플러그인. Carousel 의 autoplay, autoScroll
});

<div ref={slides.viewportRef} className={slidesLayout.viewport}>
  <Toolbar />                                    {/* 트랙 앞뒤에 다른 요소를 둘 수 있다 */}
  <div {...slides.trackProps} className={slidesLayout.track.horizontal}>
    {images.map((image, index) => (
      <div key={image.id} {...slides.slideProps(index)} className={slidesLayout.slide}>
        <ZoomArea className="touch-none">...</ZoomArea>
      </div>
    ))}
  </div>
</div>
<SlidesAnnouncer slides={slides} rotating={false} counter />

// 키를 받을 요소에서. Carousel 은 루트의 onKeyDown 에 둔다
onKeyDown={(event) => moveWithKeys(slides, event)}
```

| `useInternalSlides` 가 돌려주는 것                           | 뜻                                                                                        |
| ---------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| `api`                                                | Embla 의 `EmblaCarouselType`. 엔진이 붙기 전(서버, hydration)에는 `undefined`             |
| `selected`                                           | 멈춘 자리. 자리 수에 맞춘 값                                                              |
| `snapCount`, `slideCount`                            | 멈출 자리 수, 장 수. 엔진이 붙기 전에는 `estimateSlides` 의 값                            |
| `canScrollPrev`, `canScrollNext`                     | 끝에 닿지 않았는지. `loop` 면 늘 `true`                                                   |
| `dragging`                                           | 누르거나 끄는 중                                                                          |
| `orientation`, `direction`, `reducedMotion`          | 쓰는 방향, 읽은 글 방향, `prefers-reduced-motion`                                         |
| `scrollTo(snap, jump?)`                              | 자리를 옮긴다. `onValueChange` 를 거친다. `jump` 를 생략하면 줄인 동작일 때만 바로 옮긴다 |
| `scrollPrev(jump?)`, `scrollNext(jump?)`             | 한 자리 앞, 뒤. 끝이면 아무것도 하지 않는다                                               |
| `cancelDrag()`                                       | 끄는 중이면 끌기를 버리고 지금 자리로 돌아간다. 아니면 아무것도 하지 않는다               |
| `firstSlideOf(snap)`                                 | 그 자리의 첫 장 번호                                                                      |
| `viewportRef`                                        | Embla 의 root 가 될 요소에 단다                                                           |
| `trackProps`                                         | 트랙에 펼친다. `data-slides-track` 과 CSS 변수(`--slides-per-view` 등)                    |
| `slideProps(index)`                                  | 장마다 펼친다. `role="group"`, `aria-roledescription`, "N장 중 M번째", `inert`, `data-*`  |
| `slideState(index)`                                  | `{ index, selected, inView }`                                                             |

- `moveWithKeys(slides, event)` 는 키를 처리했으면 `true` 입니다. 입력 칸, 선택 상자, 편집 영역에서 누른 키와 이미 `preventDefault` 된 키는 건너뜁니다.
- `SlidesAnnouncer` 는 `rotating` 이면 `aria-live="off"`, 아니면 `polite` 입니다. `counter` 면 "2 / 5" 를 보이고, 알림 문장은 화면에서 숨깁니다.

### 왜 이렇게

- **값이 먼저.** 버튼, 키, `scrollTo` 는 상태를 바꾸고 layout effect 가 엔진을 그 자리로 옮깁니다. 제어 컴포넌트의 부모가 값을 바꾸지 않으면 트랙은 움직이지 않습니다. 끌기와 자동 넘김처럼 엔진이 먼저 움직인 것은 `select` 이벤트로 값에 알리고, 부모가 받지 않으면 되돌아갑니다(`engineSnap` 이 effect 를 다시 돌린다).
- **서버 렌더링.** 장의 폭, 간격, 첫 자리가 CSS 변수(`--slides-per-view`, `--slides-gap`, `--slides-offset`)라서 엔진 없이도 줄을 섭니다. 엔진은 effect 에서 붙고 인라인 `transform` 으로 CSS 의 `transform` 을 덮습니다. `useSyncExternalStore` 의 서버 값이 `null` 이라 hydration 도 같은 추정으로 그립니다. 간격은 엔진이 붙기 전에 트랙에서 재서 `--slides-gap` 에 씁니다.
- **보이는 장.** 뷰포트와 1px 넘게 겹치는 장입니다(`getBoundingClientRect`). IntersectionObserver 는 가장자리에 닿기만 한 장도 겹친다고 보므로, Embla 의 `slidesInView`, `settle`, `select` 이벤트 때마다 다시 잽니다. 고른 장은 움직이기 전부터 `inert` 가 아니어서 바로 포커스를 받습니다.
- **끌기 허락.** `watchDrag` 는 ref 로 최신 함수를 읽어서, 바뀌어도 엔진을 다시 만들지 않습니다. 마우스(`mousedown`)와 터치(`touchstart`) 모두 이 함수를 거칩니다. 손가락이 둘이면 끌기를 시작하지 않습니다.
- **`cancelDrag`.** Embla 8 에는 진행 중인 끌기를 멈추는 공개 API 가 없습니다. `reInit()` 이 드래그 핸들러를 새로 만들어 끌기의 리스너와 상태를 버리고, 끌기 전 자리(`selectedScrollSnap`)에서 다시 그립니다. 그래서 끄는 중일 때만 부르고, `pointerUp` 이 오지 않으므로 `dragging` 은 `reInit` 때 엔진에서 다시 읽습니다.
- **두 번째 손가락.** 뷰포트의 `touchstart` 에 손가락이 둘이면 `cancelDrag` 를 부릅니다. Embla 는 두 손가락의 `touchmove` 에서야 놓고, 그때 튕긴 속도로 다음 장으로 넘어갈 수 있습니다. 확대를 시작하는 순간 지금 장으로 돌아가야 합니다.
- **Tab 과 포커스.** Embla 의 `watchFocus` 는 Tab 으로 들어간 장을 그 자리로 옮깁니다. 다 보이는 장까지 옮기면 보이던 장이 밀려나 Tab 이 화면 밖으로 이어지므로, 잘려 보이는 장일 때만 옮깁니다(`cutOffByTheViewport`). 옮기지 않으면 브라우저가 뷰포트의 `scrollLeft` 를 바꿔 트랙이 어긋납니다.
- **키는 따로.** 엔진은 키 리스너를 달지 않고 전파도 막지 않습니다. `moveWithKeys` 를 붙이는 쪽만 방향키를 받습니다. 장 안에서 누른 키는 `flushSync` 로 새 장을 그린 뒤 그 장에 포커스를 옮깁니다. 떠난 장이 `inert` 가 되면서 포커스를 잃지 않게 하려는 것입니다.
- **움직임.** Embla 의 `duration` 은 ms 가 아니라 물리 값입니다. 14 에서 1% 안쪽에 드는 데 약 270ms 로 `--ids-motion-normal`(250ms)에 가장 가깝습니다. 줄인 동작이면 버튼, 키, `scrollTo` 는 `jump` 로 바로 옮깁니다.
- **`touch-action`.** 트랙에만 둡니다(가로 `pan-y pinch-zoom`, 세로 `pan-x pinch-zoom`). 장과 그 안에는 두지 않으므로 확대 영역이 `touch-none` 을 가질 수 있습니다. 브라우저는 조상과의 교집합으로 동작합니다.
- **트랙 찾기.** Embla 의 `container` 를 `[data-slides-track]` 로 찾습니다. 그래서 트랙 앞뒤에 버튼을 둘 수 있습니다(Carousel 의 이전, 다음 버튼이 트랙 앞에 있어 Tab 순서가 화면과 같다).
- **플러그인은 밖에서.** 이 폴더는 `embla-carousel-autoplay`, `embla-carousel-auto-scroll` 을 import 하지 않습니다. Carousel 의 `useCarousel`(`use-carousel.ts`)이 불러 `plugins` 로 넘기므로, 이 엔진만 쓰는 번들과 `useCarousel` 을 부르지 않는 Carousel 은 두 플러그인을 싣지 않습니다. 모듈 최상위에는 부수 효과가 없습니다.

### 알아둘 것

- 트랙의 자식이 곧 장입니다(Embla 는 `container.children` 을 씁니다). 장이 아닌 요소를 트랙에 넣지 않고, 트랙은 뷰포트의 직계 자식으로 둡니다. IntersectionObserver 의 root 가 트랙의 부모입니다.
- `direction` 을 주면 뷰포트의 CSS `direction` 과 같아야 합니다. 다르면 트랙이 반대로 움직입니다.
- `reInit`(크기 변화, 장 수 변화, `cancelDrag`)은 플러그인을 새로 만듭니다. 재생 상태를 가진 쪽은 `reInit` 이벤트 때 다시 맞춥니다(Carousel 의 `use-carousel-motion.ts`).
- 세로는 뷰포트에 높이가 있어야 합니다. 높이가 없으면 모든 장이 늘어섭니다.
- 이 폴더를 바꾸면 Carousel 과 Image.Viewer 가 함께 바뀝니다. `tests/carousel.test.tsx` 의 `engine:` 테스트가 Image.Viewer 가 기대는 동작(끌기 거절, `cancelDrag`, 두 번째 손가락, 키 없음, `touch-action`)을 확인합니다.
- Embla 9(정식)가 나오면 이 폴더만 옮깁니다. 장 이름과 알림은 Embla 의 접근성 플러그인 대신 `useInternalTranslate` 로 씁니다.

## lib/state-props.ts

파트의 `className`, `style`, `children` 이 파트의 state 를 받는 함수일 수도 있게 하는 타입과 풀이 함수입니다.

### 쓰는 곳

- `resolveState`, `StateValue`: Avatar, AvatarGroup, Badge, Card, Chip, Image, Item
- `resolveState`, `StateRenderProps`: Accordion
- `resolveState`: Select, ChipField, ColorField, FileField, ColorPicker

### 쓰는 법

```tsx
// components/data/badge/index.tsx
className?: StateValue<string | undefined, State>;
style?: StateValue<CSSProperties | undefined, State>;

// components/data/badge/root.tsx
<span
  {...rest}
  data-badge=""
  className={styles.root({ className: resolveState(className, state) })}
  style={resolveState(style, state)}
>
```

### 왜 이렇게

- Base UI 의 관례입니다. 앱이 상태의 사본을 따로 들고 있지 않아도 파트의 상태에 따라 클래스, 스타일, 내용을 가를 수 있습니다.

### 알아둘 것

- `resolveState` 는 함수면 무조건 state 를 넣어 부릅니다. 함수 자체가 값인 prop 에는 쓰지 않습니다.

## lib/status-palette.ts

상태를 알리는 컴포넌트가 함께 쓰는 color scheme(`StatusColorScheme`), 기본 아이콘(`statusIcons`), 알리는 강도(`announcedAssertively`)입니다.

### 쓰는 곳

- Alert: `Alert.ColorScheme` 이 `StatusColorScheme` 이고, `Alert.Icon` 의 기본 아이콘과 `role`, `aria-live` 를 여기서 정합니다.

### 쓰는 법

```tsx
// components/feedback/alert/root.tsx
const assertive = announcedAssertively.has(colorScheme);
<div role={role ?? (assertive ? 'alert' : 'status')} />

// components/feedback/alert/parts/icon.tsx
const Glyph = statusIcons[state.colorScheme];
```

### 왜 이렇게

- warning, danger 만 `assertive` 입니다. 읽던 내용을 끊고 알릴 만큼 급한 것은 이 둘이고, 나머지는 읽기가 끝난 뒤에 알립니다(`polite`).
- `neutral` 도 아이콘을 가집니다. Alert 는 `neutral` 에서 `Alert.Icon` 을 적었을 때만 그리지만, 적으면 ⓘ 가 기본입니다.

### 알아둘 것

- 색은 여기 없습니다. Alert 의 `--alert-*` 변수가 scheme 마다 색을 정하고, 테스트가 그 변수 이름을 봅니다.
- scheme 을 더하면 `statusIcons` 가 `satisfies Record<StatusColorScheme, unknown>` 로 빠진 아이콘을 알려 줍니다. 쓰는 컴포넌트의 `colorScheme` variant 도 함께 더합니다.

## hooks/use-pressable-child.ts

`asChild` 로 받은 자식이 누를 수 있는 요소인지 알려 주는 hook(`useInternalPressableChild`)입니다. Card 와 Item 이 `interactive` 같은 prop 없이 hover와 포커스 표시를 켤지 정할 때 씁니다.

### 쓰는 곳

- Card(`root.tsx`), Item(`root.tsx`)

### 쓰는 법

```tsx
const child = useInternalPressableChild<HTMLDivElement>(asChild, children);
const interactive = onClick != null || child.pressable;

<Root {...rest} ref={mergeRefs(ref, child.ref)} />;
```

### 왜 이렇게

- 먼저 JSX 를 봅니다([`isPressableElement`](../utils/README.md#childrents)). `<button>` 이거나 `href` 를 받은 요소면 서버 HTML 부터 누를 수 있는 면입니다.
- `to` 만 받는 라우터 링크, `Accordion.Trigger`, `motion.button` 처럼 무엇을 그릴지 JSX 로 알 수 없는 컴포넌트는, 마운트된 뒤 ref 로 그려진 요소가 `a[href]`, `button`, `role="button"`, `role="link"` 인지 봅니다. 그래서 이런 자식은 hydration 뒤에 hover와 포커스 표시가 켜집니다.
- 예전의 `interactive` prop 이 하던 일입니다. 앱이 알려 주지 않아도 자식이 스스로 말합니다.

### 알아둘 것

- 판단은 ref 가 붙을 때 한 번 합니다. 같은 자식이 나중에 다른 태그로 바뀌면, 새 요소에 ref 가 다시 붙을 때 다시 봅니다.

## hooks/use-surface.ts

카드나 목록 행처럼 통째로 누르는 표면의 누르기와 인터랙션 상태를 다루는 hook(`useInternalSurface`)입니다. 이름과 설명은 [hooks/use-labelling.ts](#hooksuse-labellingts), 파트의 id 는 [hooks/use-registered-id.ts](#hooksuse-registered-idts) 가 잇습니다.

### 쓰는 곳

- Card(`use-card.ts`), Item(`use-item.ts`)

### 쓰는 법

```tsx
// components/data/card/root.tsx
const titleIsTheButton = interactive && !asChild && containsElementOfType(children, CARD_TITLE);
const { interaction, props, dataProps, labelling, descriptionId, register } = useInternalCard({
  interactive,
  asChild,
  disabled,
  titleIsTheButton,
  handlers: { onClick, onKeyDown, onKeyUp, onFocus, onBlur, onPointerEnter /* ... */ },
});

<CardContext
  value={{ styles, trigger: titleIsTheButton ? { disabled, describedBy: descriptionId } : null, ...register }}
>
  <Root {...rest} {...props} {...labelling} {...dataProps}>...</Root>
</CardContext>

// components/data/card/parts/title.tsx
<Part {...props} asChild={asChild} id={titleId} kind="title" className={styles.title({ className })}>
  {titleContent({ trigger, asChild, children })}
</Part>
```

### 왜 이렇게

- 누를 수 있는 표면은 세 가지입니다.
  - Title 이 있으면(`titleIsTheButton`) 루트는 평범한 `div` 로 남고 Title 이 버튼이 됩니다([parts/surface-trigger.tsx](#partssurface-triggertsx)). 루트의 `onClick` 은 안쪽 컨트롤이 아닌 곳을 누를 때와 Title 버튼이 눌릴 때 불립니다. 그래서 `Card.Action`, `Item.Actions` 의 버튼이 버튼 안에 들어가지 않습니다(axe `nested-interactive`).
  - Title 이 없으면 루트가 [hooks/use-pressable.ts](#hooksuse-pressablets) 로 button 이 됩니다. 이때 안에 다른 버튼을 두지 않습니다.
  - `asChild` 면 자식(보통 링크)이 자기 의미를 그대로 갖고 인터랙션 상태만 얻습니다.
- Title 을 찾는 일은 `containsElementOfType`(utils/children.ts)이 JSX 를 훑어 합니다. layout effect 로 등록된 id 를 기다리지 않으므로 서버 HTML 부터 역할이 맞습니다. 자식이 함수이거나 Title 이 직접 만든 컴포넌트 안에 있으면 찾지 못하고 루트가 버튼이 됩니다.
- disabled 인 Title 모드 표면은 루트에 `aria-disabled` 를 붙입니다. 흐려진 카드 글자가 비활성 컴포넌트의 일부로 읽히고, axe 도 그 글자의 대비를 재지 않습니다.
- 누를 수 없는 표면은 hover 나 press 가 없으므로 `data-hovered` 같은 속성을 붙이지 않습니다(`dataProps` 가 빈 객체).

### 알아둘 것

- Item 은 `selected` 를 `aria-pressed` 로 알립니다(`current` 가 아닐 때). Title 모드면 Title 버튼에, 아니면 루트에 붙습니다.

## hooks/use-labelling.ts

누르는 표면을 Title 과 Description 에 잇는 hook(`useInternalLabelling(surfaceIsTheButton)`)입니다. 파트가 등록하는 id 를 상태로 들고, 루트에 줄 `labelling` 과 Title 버튼에 줄 `descriptionId`, 파트에 줄 `register` 를 돌려줍니다.

### 쓰는 곳

- Card(`use-card.ts`), Item(`use-item.ts`)

### 왜 이렇게

- 루트가 버튼일 때는 Title 을 이름으로, Description 을 설명으로 씁니다(`aria-labelledby`, `aria-describedby`). 연결하지 않으면 안의 글자가 모두 하나의 긴 이름으로 읽힙니다.
- Title 모드에서는 버튼의 글자가 곧 이름이고 설명만 `aria-describedby` 로 잇습니다(`descriptionId`).

### 알아둘 것

- 누를 수 없는 표면과 Title 모드 표면은 `labelling` 이 빈 객체라 루트에 `aria-labelledby` 를 붙이지 않습니다.
- 바꾸면 Card 와 Item 의 접근 가능한 이름과 설명이 함께 바뀝니다.

## hooks/use-registered-id.ts

파트가 마운트돼 있는 동안 자기 id 를 루트에 등록하는 hook(`useInternalRegisteredId(register, own)`)입니다. `own` 이 없으면 `useId()` 로 만든 id 를 씁니다.

### 쓰는 곳

- Card.Title, Card.Description, Item.Title, Item.Description, Chip.Label: `useInternalRegisteredId(setTitleId, id)` 처럼 [hooks/use-labelling.ts](#hooksuse-labellingts) 의 등록 함수와 함께
- Chip.Close: `useInternalRegisteredId(undefined, id)` 로 안정된 id 만 받습니다.
- [`field-popup/`](./field-popup/README.md) 의 `FieldPopupHeader`: 제목 id 를 팝업의 `aria-labelledby` 로 등록합니다.

### 왜 이렇게

- layout effect 에서 등록하고 cleanup 에서 `undefined` 로 지웁니다. 그래서 표면은 실제로 있는 파트만 가리키고, 그리기 전에 id 가 이어집니다.
- `register` 가 바뀔 때만 다시 등록합니다. 렌더마다 등록하면 루트의 상태가 바뀌어 다시 그리기가 이어집니다.

### 알아둘 것

- 바꾸면 Card, Item, Chip 과 필드 팝업의 `aria-labelledby`, `aria-describedby` 가 함께 바뀝니다.

## parts/surface-trigger.tsx

누를 수 있는 Card, Item 의 Title 이 그리는 버튼입니다. `titleContent({ trigger, asChild, children })` 은 `trigger` 가 있으면 Title 의 내용을 `<button type="button" data-surface-trigger data-field-input>` 으로 감쌉니다.

### 쓰는 곳

- Card.Title, Item.Title. Item 은 `overflow="truncate"` 면 버튼에 `block truncate` 를 줍니다.

### 왜 이렇게

- `asChild` 면 자식 요소(`<h3>`)는 그대로 두고 그 안의 내용을 버튼으로 감쌉니다. 제목 안에 버튼이 있는 모양이 Accordion 헤더와 같습니다.
- 버튼은 native 라서 Enter 는 누를 때, Space 는 뗄 때 누르고, `disabled` 면 Tab 에서 빠집니다.
- 다만 Firefox 와 WebKit 은 다른 곳에서 누른 Space 를 이 버튼 위에서 떼도 클릭합니다. 버튼은 [hooks/use-surface-trigger-space.ts](#hooksuse-surface-trigger-spacets) 로 Space 가 자기 위에서 눌렸는지 기억하고, 아니면 keyup 을 막아 Chromium 처럼 누르지 않습니다(`tests/card.test.tsx`).
- `data-field-input` 이 있어서 루트의 `focus-ring` 이 `:has([data-field-input]:focus-visible)` 로 카드 전체에 링을 그립니다. 버튼 자체에는 링을 그리지 않습니다.
- 버튼은 제목의 배치를 이어받습니다(`inline-flex items-center gap-[inherit]`). Item.Title 처럼 아이콘과 글자를 나란히 두는 제목도 모양이 바뀌지 않습니다.
- 설명(`describedBy`)과 눌림(`pressed`)은 루트가 정한 `trigger` 객체로 받습니다.

## hooks/use-surface-trigger-space.ts

[parts/surface-trigger.tsx](#partssurface-triggertsx) 의 Title 버튼이 쓰는 키 핸들러 hook(`useInternalSurfaceTriggerSpace`)입니다. `onKeyDown`, `onKeyUp`, `onBlur` 를 돌려주고, 버튼에 그대로 펼칩니다.

### 쓰는 곳

- `parts/surface-trigger.tsx` 의 `TriggerButton`(Card.Title, Item.Title)

### 왜 이렇게

- Firefox 와 WebKit 은 다른 곳에서 누른 Space 를 버튼 위에서 떼도 클릭합니다. Space 가 이 버튼 위에서 눌렸는지 `spaceWentDownHere` 에 기억하고, 아니면 keyup 의 기본 동작을 막습니다.
- 포커스가 떠나면 기억을 지웁니다. 다시 돌아와 뗀 Space 가 클릭이 되지 않게 합니다.

### 알아둘 것

- 바꾸면 Card 와 Item 의 Title 버튼이 Firefox, WebKit 에서 눌리는 조건이 바뀝니다. `tests/card.test.tsx` 가 확인합니다.

## surfaces/lib/toggle-surface.ts

켜고 끄는 컨트롤의 variant 클래스입니다. variant 는 켜진(pressed) 모양을 정합니다.

### 쓰는 곳

- Toggle: `variant`. 크기는 `controlSurface.size`
- IconToggle: `glyphVariant`(`variant` 에 `transparent` 를 더한 것). 크기는 `iconSquare.size`

### 쓰는 법

```tsx
// components/action/toggle/style.ts
export const toggleStyle = tv({
  base: controlSurface.base,
  variants: {
    variant: toggleSurface.variant,
    colorScheme: controlSurface.colorScheme,
    size: controlSurface.size,
  },
  defaultVariants: { variant: 'ghost', colorScheme: 'primary', size: 'standard' },
});
```

### 왜 이렇게

- toggle 은 꺼져 있을 때 조용합니다. 꺼진 상태의 배경은 모두 투명하고 outline 만 테두리를 그립니다.

| variant            | 켜짐(`data-pressed`)                                                     |
| ------------------ | ------------------------------------------------------------------------ |
| `ghost`, `outline` | press state layer(`data-pressed:state-press`). 글자는 그대로 `text-neutral-strong`, 상태 계열은 `text-scheme` |
| `soft`             | `bg-scheme-soft` 배경과 `text-on-scheme-soft` 글자, `state-scheme`   |
| `solid`            | `bg-scheme-solid` 배경과 `text-on-scheme-solid` 글자, `shadow-xs`                    |
| `glossy`           | `bg-scheme-solid` 배경과 `text-on-scheme-solid` 글자, 광택, 진한 가장자리, `shadow-sm` |
| `transparent`      | 배경 없이 아이콘만 `text-scheme`. IconToggle 만                          |

- 색은 [surfaces/lib/control-surface.ts](#surfaceslibcontrol-surfacets) 와 같은 scheme utility 에서 옵니다. `compoundVariants` 가 neutral 의 primary ring 과 상태 계열의 `quietInStatusColor` 를 더합니다.
- 꺼진 동안의 hover 와 press 는 모든 variant 가 state layer(`state-hover`, `state-press`)입니다. 켜진 동안에는 `data-hovered`, `data-active` 가 붙지 않으므로 층이 켜진 모양을 바꾸지 않습니다.
- `transparent` 는 `glyphVariant` 에만 있습니다. 글자 Toggle 이 배경 없이 색만 바꾸면 켜짐을 색으로만 알리게 됩니다. IconToggle 은 `icon` 함수로 채운 아이콘을 바꿀 수 있습니다.
- 꺼진 `transparent` 는 scheme 과 상관없이 `text-neutral-strong` 입니다. ghost 처럼 상태 scheme 에서 `text-X` 를 쓰면 `colorScheme="danger"` 하트가 꺼져서도 빨갛습니다. 켜진 동안은 `data-hovered` 와 `data-active` 가 붙지 않으므로(pressed > active > hovered), `transparent` 는 `useInternalToggle` 이 켜진 동안에만 붙이는 `data-pressed-hovered`, `data-pressed-active` 로 불투명도를 내립니다. 다른 variant 는 이 속성을 읽지 않으므로 켜진 모양이 hover 와 press 에도 그대로입니다.
- 켜진 `ghost`, `outline` 은 색 있는 배경을 칠하지 않고 press 층만 남깁니다. 층은 상태 scheme 에서 `state-scheme` 의 계열 채움 12%, 나머지는 글자색 10% 이고, `text-X` 는 그 층 아래에서도 Lc 60 을 지킵니다(IdsProvider 가 확인). 켜진 soft 는 soft 층, 켜진 solid 는 `state-fill` 입니다.
- 켜진 `glossy` 는 control-surface 의 `glossy` 층을 `data-pressed:` 로 하나씩 풀어 적습니다. Tailwind 는 소스에 글자 그대로 있는 클래스만 만들므로 접두사를 붙여 조합할 수 없습니다.
- 크기는 따로 두지 않습니다. 라벨이 있는 Toggle 은 Button 과 같은 padding 을 갖고, IconToggle 은 icon-square 로 정사각형이 됩니다.
- hovered, active, pressed 를 각각 적습니다. `interactiveDataProps` 가 셋 중 하나만 붙이므로(pressed > active > hovered), 켜진 toggle 에 마우스를 올려도 켜진 모양이 유지됩니다.
- 켜진 ghost, outline 과 누르는 동안(`data-active`)은 `state-press` 이고, hover(`state-hover`)보다 진합니다. 그래서 켜진 toggle 이 hover 한 꺼진 toggle 과 구별됩니다.

### 알아둘 것

- 꺼진 outline 은 `bg-transparent` 입니다. Button 의 outline(`bg-control-outline`)과 다릅니다.

## translate.ts

`IdsProvider` 의 `locale` 을 내려보내는 context 와, 컴포넌트가 문구, 태그, Intl 낱말을 읽는 hook 입니다.

### 쓰는 곳

- `IdsProvider`: `LanguageContext` 를 제공합니다. `locale` 을 주지 않은 provider 는 바깥 것을 물려받고, 주면 객체 전체를 바꿉니다.
- Scheduler 의 toolbar 와 일 수 칸: 태그만 바꿉니다(`{ ...language, tag }`). Calendar 와 NumberField 에 주 시작이 든 태그를 넘기는 prop 이 없어서입니다.
- 문구를 그리는 모든 컴포넌트와 hook: `useInternalTranslate()`. Editor 는 자기 카탈로그를 넘깁니다(`useInternalTranslate(editorMessages)`).
- 날짜, 시간, 숫자, 전화번호 컴포넌트: `useInternalProviderLocale()`.

### 쓰는 법

```tsx
const t = useInternalTranslate();
<button aria-label={t('dialog.close')} />;
t('common.removeItem', { label }); // 값을 끼우는 문구

// 기본값이 함수인 prop 은 본문에서 만든다
const getValueLabel = getValueLabelProp ?? ((value: number, max: number) => t('rating.valueLabel', { value, max }));
```

### 왜 이렇게

- `t(key, values)` 는 provider 의 locale 에서 찾고, 없으면 그 `base`, 다시 그 `base` 순서로 찾습니다. locale 이 없으면 한국어 기본값을 씁니다. 기본값은 넘긴 카탈로그에서 먼저 찾고, 없으면 공용 카탈로그에서 찾습니다.
- locale 과 `base` 어디에도 없는 문구는 개발 중에 키마다 한 번 `console.error` 를 내고 한국어 기본값을 씁니다. 타입이 막으므로 JavaScript 앱이나 새 버전의 문구에서만 생깁니다.
- `useInternalProviderLocale()` 은 바꾼 태그, locale 의 태그, `DEFAULT_LOCALE` 순서로 돌려줍니다. 컴포넌트는 그 값을 그대로 씁니다.
- 문구는 렌더 중에 hook 으로 읽습니다. 모듈 최상위에서 읽으면 앱의 언어를 알 수 없고, 서버에서 요청마다 언어가 다를 때 섞입니다. 그래서 `messages` 를 직접 읽는 곳은 이 모듈뿐입니다.
- 컴포넌트 밖에서 만들어지는 문구(toast 의 기본 loading 문구)는 저장해 두지 않고, 그 toast 를 그리는 `ToastView` 가 렌더할 때 `t` 로 채웁니다.
- 순수 함수(`dayPickerLabels`)는 `Translate` 나 `IntlWords` 를 인자로 받습니다.

### 알아둘 것

- `overlay.open` 항목과 toast 는 가장 바깥 `IdsProvider` 에서 그려지므로 그 provider 의 `locale` 을 씁니다.
- prop 기본값에 `t(...)` 를 쓸 수 없습니다(`t` 는 본문에서 생김). `placeholder: placeholderProp` 으로 받고 본문에서 `placeholderProp ?? t(...)` 로 씁니다.

## hooks/use-checked-writes.ts

react-hook-form 의 `register()` 처럼 바깥 코드가 `input.checked` 에 직접 쓴 값을 알아채는 hook 입니다. 컴포넌트 자신의 쓰기는 알리지 않도록 `silently` 함수를 돌려줍니다.

### 쓰는 곳

- Checkbox(`use-checkbox.ts`), Radio(`use-radio.ts`)

### 쓰는 법

```ts
// components/form/checkbox/hooks/use-checkbox.ts
const silently = useInternalCheckedWrites(inputRef, checked === true, (next) => {
  if (next !== (latest.current === true)) setChecked(next);
});

useInternalFormReset(inputRef, () => {
  // ...
  silently(() => {
    input.checked = checkedAfterReset === true;   // 자기 쓰기는 알리지 않는다
  });
});
```

### 왜 이렇게

- `register()` 와 input 을 쥔 다른 코드는 reset, `setValue` 때 `input.checked` 를 직접 씁니다. React 는 이 쓰기를 모릅니다. 그래서 input 인스턴스의 `checked` setter 를 감싸 쓰기를 알립니다.
- React 도 commit 때 렌더한 상태를 같은 setter 로 쓰고, microtask 가 돌기 전에 다시 쓸 수도 있습니다. `register()` 는 commit 중에 ref callback 에서 쓰고, 다른 곳의 layout effect 가 일으킨 동기 re-render 가 옛 상태를 그 위에 다시 칠할 수 있습니다. 그래서 쓰기가 끝난 뒤의 DOM 값은 누가 썼는지 알려 주지 않습니다.
- 대신 쓴 값을 하나씩 모아(`writesToWeigh`) 그 쓰기가 속한 commit 의 렌더 상태(`renderedAtCommit`)와 견줍니다(`weighWritesAgainst`). React 가 렌더한 값과 다른 값은 React 가 쓴 것이 아니고, 그중 마지막 값(`lastWriteNotFromReact`)을 알립니다.
- 매 commit 의 layout effect 가 그때까지 모인 쓰기를 견줍니다. ref 는 input 을 렌더하는 컴포넌트의 layout effect 보다 먼저 붙으므로, 이번 commit 에서 ref callback 이 쓴 값은 이미 모여 있습니다.
- commit 밖의 쓰기는 그 쓰기를 한 작업이 끝난 뒤 microtask 에서 견줍니다(`firstSinceLastWeighing`).
- `register()` 는 input 을 마운트하는 바로 그 commit 에서, 어떤 effect 도 setter 를 감싸기 전에 기본값을 씁니다. 그래서 감싸기는 ref 가 붙은 뒤에 도는 layout effect 에서 하고, 그때 찾은 값(`writtenBeforeWrapping`)을 한 번 알립니다. passive effect 였다면 그 사이의 re-render 가 옛 상태를 먼저 칠합니다.

### 알아둘 것

- 마운트할 때 DOM 값이 한 번 그대로 알려집니다. `onWrite` 는 지금 상태와 같은 값을 무시해야 합니다. Checkbox 는 `indeterminate` 를 `false` 로 덮지 않도록 `latest.current === true` 와 비교합니다.
- 컴포넌트가 `input.checked` 에 직접 쓸 때는 반드시 `silently(() => ...)` 안에서 씁니다. 그 안의 쓰기는 `writingSilently` 로 표시돼 모으지 않습니다. 밖에서 쓰면 자기 쓰기가 바깥 쓰기로 알려져 `onCheckedChange` 가 불립니다.
- cleanup 은 인스턴스에 있던 descriptor 를 되돌리고, 없었으면 인스턴스 속성을 지워 prototype 의 setter 로 돌아갑니다.
- 브라우저의 폼 reset 은 JS setter 를 거치지 않으므로 이 hook 이 보지 못합니다. reset 은 [`useInternalFormReset`](../hooks/README.md#use-form-resetts) 이 맡습니다.

## hooks/use-copy-feedback.ts

복사 버튼의 hook 입니다. `read()` 가 돌려준 글을 클립보드에 쓰고, 쓰기에 성공하면 1.5초 동안 `copied` 를 `true` 로 둡니다.

### 쓰는 곳

- CodeBlock(`code-block/parts/copy.tsx`), Message(`message/parts/copy.tsx`), ColorPicker(`color-picker/hooks/use-color-picker.ts`)

### 쓰는 법

```tsx
const { copied, copy } = useInternalCopyFeedback(() => text ?? readContent());

<IconButton
  aria-label={copied ? t('message.copied') : t('message.copy')}
  data-copied={copied ? '' : undefined}
  onClick={mergeEventHandlers(onClick, copy)}
/>
<span role="status" className="sr-only">{copied ? t('message.copied') : ''}</span>
```

### 왜 이렇게

- 글은 누를 때 `read()` 로 읽습니다. Message 는 본문의 `innerText` 를 그때 읽어야 바뀐 본문이 복사됩니다.
- 상태는 불린이 아니라 복사한 횟수입니다. 1.5초 안에 다시 누르면 횟수가 바뀌어 effect 가 타이머를 새로 걸고, 마지막 복사로부터 1.5초를 셉니다.
- `writeText` 가 거절되면(권한, 포커스 없음) `copied` 를 켜지 않습니다. 복사하지 못했는데 복사했다고 알리지 않기 위해서입니다.

### 알아둘 것

- 문구와 `role="status"` 알림은 컴포넌트가 그립니다. 문구 키가 컴포넌트마다 달라서입니다.
- 클립보드를 쓸 수 없는 환경은 [`useInternalClipboardSupport`](../hooks/README.md#use-clipboard-supportts) 로 먼저 거릅니다. 이 hook 은 그 판정을 하지 않습니다.
