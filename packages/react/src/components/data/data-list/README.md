# DataList

한 대상의 항목 이름과 값을 짝지어 보여 줍니다. 주문 요약, 행사 정보, 클라이언트 정보처럼 읽기만 하는 내용에 씁니다.

- **무엇과 다른가.** 같은 열을 가진 대상이 여럿이면 [Table](../table/README.md) 입니다. 대상 하나가 한 줄이면 [Item](../item/README.md) 입니다. DataList 는 대상이 하나이고 속성이 여럿입니다.
- **구조가 곧 접근성.** `dl`, `dt`, `dd` 라 스크린 리더가 이름과 값을 짝으로 읽습니다.
- **이름 열.** 가장 긴 이름에 맞추고 전체의 40%를 넘지 않습니다. 긴 이름과 띄어쓰기 없는 긴 값은 자기 열 안에서 줄을 바꿉니다.
- **너비.** 부모 너비를 다 채웁니다(`w-full min-w-0`). 너비는 감싸는 요소가 정합니다.

```tsx
import { DataList } from '@gsainfoteam/ids-react';

<DataList>
  <DataList.Item>
    <DataList.Label>날짜</DataList.Label>
    <DataList.Value>10월 2일 금요일</DataList.Value>
  </DataList.Item>
  <DataList.Item>
    <DataList.Label>모이는 장소</DataList.Label>
    <DataList.Value>학생회관 1층</DataList.Value>
  </DataList.Item>
</DataList>;
```

## 배치

```tsx
<DataList />                         // 이름 옆에 값
<DataList align="end" />             // 값을 끝에 붙인다. 금액에 쓴다
<DataList orientation="vertical" />  // 이름 아래에 값. 문장이나 좁은 자리에 쓴다
```

## 값

```tsx
<DataList.Item>
  <DataList.Label>돌아갈 주소</DataList.Label>
  <DataList.Value>
    <Link href="https://ziggle.gistory.me">ziggle.gistory.me</Link>
  </DataList.Value>
  <DataList.Value>
    <Link href="https://gistory.me">gistory.me</Link>
  </DataList.Value>
</DataList.Item>
```

- Value 에는 글자, `Chip`, `Link`, `InlineField` 처럼 무엇이든 넣습니다.
- 한 이름에 값이 여럿이면 Value 를 이어서 둡니다. 값 열에 차례로 쌓입니다.

## 합계

```tsx
<DataList align="end">{/* 상품 금액, 배송비 */}</DataList>
<Divider />
<DataList align="end">{/* 결제 금액 */}</DataList>
```

- `dl` 안에는 Divider 를 둘 수 없습니다. 선을 그으려면 DataList 를 나눕니다.

## 속성

| 속성             | 기본 / 동작                                       |
| ---------------- | ------------------------------------------------- |
| `orientation`    | `horizontal`(기본) / `vertical`                   |
| `align`          | `start`(기본) / `end`. 가로일 때 값의 정렬        |
| `size`           | `standard`(기본) / `tiny`                         |
| 그 외 native 속성 | `dl` 로 간다. 파트는 각각 `div`, `dt`, `dd` 로 간다 |
