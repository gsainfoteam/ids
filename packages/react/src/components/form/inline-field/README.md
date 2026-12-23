# InlineField

평소에는 글자로 보이다가, 누르면 같은 자리에서 입력이 되는 한 줄 필드입니다. 이름 바꾸기처럼 읽는 일이 많고 고치는 일이 드문 값에 씁니다.

- **같은 자리.** 입력은 글자와 같은 상자를 씁니다. 편집을 시작해도 글자와 주변 요소가 움직이지 않고, 치는 만큼 넓어집니다.
- **글자 모양은 부모가.** 크기, 굵기, 색을 감싸는 요소에서 물려받습니다. 제목 안에 두면 제목처럼, 본문 안에 두면 본문처럼 보입니다.
- **저장할 때만 알립니다.** `onValueChange` 는 저장할 때 한 번 불립니다. 치는 동안에는 불리지 않고, 값이 그대로면 저장해도 불리지 않습니다.
- **스크린 리더.** 글자는 버튼이고 `클라이언트 이름 지글` 처럼 이름과 값을 함께 읽힙니다. 편집 중에는 같은 이름의 입력입니다.
- **너비.** 글자만큼 차지하고 부모보다 넓어지지 않습니다. 넘치는 글자는 줄임표로 줄입니다.

```tsx
import { InlineField } from '@gsainfoteam/ids-react';

<InlineField aria-label="클라이언트 이름" defaultValue="새 클라이언트" />;
```

## 값

```tsx
<InlineField aria-label="이름" defaultValue="인포팀" />                  // 비제어
<InlineField aria-label="이름" value={name} onValueChange={setName} />  // 제어. 저장한 문자열을 받는다
```

## 편집

| 동작                                 | 결과                                                         |
| ------------------------------------ | ------------------------------------------------------------ |
| 누르기, 버튼에서 `Enter` 나 `Space`  | 편집을 시작하고 글자를 모두 선택한다                         |
| `Enter`                              | 저장하고 글자로 돌아온다. 폼은 보내지 않는다                 |
| `Escape`                             | 고친 것을 버리고 글자로 돌아온다. 바깥 Dialog 는 닫히지 않는다 |
| 바깥 누르기, `Tab`                   | 저장하고 포커스는 옮겨 간 곳에 둔다                          |
| 다른 창으로 갔다 오기                | 편집이 그대로 남는다                                         |

메뉴나 버튼에서 편집을 시작하려면 `editing` 을 제어합니다.

```tsx
const [editing, setEditing] = useState(false);

<InlineField
  aria-label="대화 제목"
  value={title}
  onValueChange={setTitle}
  editing={editing}
  onEditingChange={setEditing}
/>

<Menu.Item onClick={() => setEditing(true)}>
  <PencilIcon />
  이름 바꾸기
</Menu.Item>
```

## 저장할 수 없는 값

`required`, `maxLength`, `pattern`, `type` 같은 native 검증을 그대로 씁니다.

```tsx
<InlineField aria-label="이름" defaultValue="인포팀" required maxLength={20} />
```

- `Enter` 를 누르면 브라우저가 이유를 알리고 편집이 이어집니다.
- 바깥을 누르면 고친 것을 버리고 전에 저장한 값으로 돌아옵니다.

## 제목 안에서

```tsx
<Card.Title asChild>
  <h2>
    <InlineField aria-label="클라이언트 이름" defaultValue="새 클라이언트" />
  </h2>
</Card.Title>
```

## 폼

```tsx
<Field>
  <Field.Label>팀 이름</Field.Label>
  <InlineField name="team" defaultValue="인포팀" required />
</Field>
```

- `name` 으로 저장된 값이 제출됩니다. 편집 중인 글자는 제출되지 않습니다. 제출 버튼을 누르면 먼저 저장됩니다.
- react-hook-form 과 TanStack Form 은 `controlMode="value"` 로 연결합니다.
- `<button type="reset">` 은 `defaultValue` 로 되돌리고 `onValueChange` 를 부르지 않습니다.

## 속성

| 속성                                              | 기본 / 동작                                             |
| ------------------------------------------------- | ------------------------------------------------------- |
| `value` / `defaultValue`                          | 저장된 문자열                                           |
| `onValueChange`                                   | `(value: string) => void`. 저장할 때 불린다             |
| `editing` / `defaultEditing` / `onEditingChange`  | 편집 중인지                                             |
| `placeholder`                                     | 값이 비었을 때 흐리게 보이는 글자                       |
| `disabled`                                        | 누를 수 없고 흐려진다                                   |
| `aria-invalid`                                    | 오류 표시(danger 색). Field 안이면 Field 가 넘긴다      |
| 그 외 native 속성                                 | 편집할 때 나오는 `<input>` 으로 간다                    |
| `ref`, `id`                                       | 글자 버튼으로 간다                                      |

## 알아둘 것

- 상자가 글자보다 좌우로 8px, 위아래로 4px 넓습니다. 글자 줄을 맞추려고 그만큼 바깥으로 나가므로, 옆 요소와는 12px 이상 띄웁니다.
- 고칠 권한이 없는 사람에게는 InlineField 대신 글자를 그대로 그립니다.
- 여러 줄 글이나 저장, 취소 버튼이 필요한 편집에는 맞지 않습니다. `TextArea` 와 버튼으로 만듭니다.
