# Chatbot

Storybook `Blocks/Chatbot/*`. AI 챗봇 화면 다섯 가지입니다.

| 구현       | 화면                                                                                                  |
| ---------- | ----------------------------------------------------------------------------------------------------- |
| `Welcome`  | 새 대화. 인사, 첨부와 웹 검색이 붙은 입력창, 누르면 입력창에 들어가는 추천 질문 카드, 모델 고르기.       |
| `Thread`   | 대화 기록 사이드바와 대화. 생각 과정과 도구 호출을 접어 두고, 표로 답하고, 출처와 평가 버튼을 단다.      |
| `Research` | 검색형 답. 출처 카드 넷, 번호를 단 답, 순서 목록, 출처 탭, 이어서 많이 묻는 질문.                        |
| `Widget`   | 사이트 오른쪽 아래 버튼으로 여는 작은 상담 창. 자주 묻는 것을 칩으로 고른다.                             |
| `Simple`   | 대화 한 줄기만 있는 가장 단순한 챗봇. 표와 목록으로 답하고, 아래에 도구가 붙은 입력창.                    |

- **쓰인 컴포넌트.** Accordion, Alert, AspectRatio, Avatar, Bubble, Button, Card, Chip, ChipGroup, Divider, Drawer, FloatingButton, IconButton, IconToggle, InlineField, Item, ItemGroup, Marker, Menu, Message, MessageScroller, Popover, PromptInput, Select, Skeleton, Spacer, Table, Tabs, toast
- **채팅 파트.** 각 블록이 무엇으로 그렸는지입니다.
  - 내 말과 답(Message): `Message`. 내 말은 `align="end"` 와 `Bubble`. 답은 말풍선 없이 본문을 폭 그대로 쓰고, 상담 창인 Widget 만 답도 `Bubble` 에 담는다.
  - 답 아래 버튼: `Message.Actions` 안의 `Message.Copy`, `IconToggle`, `IconButton`. 대화가 아닌 Research 는 버튼을 직접 놓는다.
  - 생각 과정(Reasoning), 도구 호출(Tool): `Accordion variant="soft"` 항목. 도구에 넘긴 값은 `Table`.
  - 진행 중 표시: `Marker aria-busy`. 끝난 일은 아이콘을 둔 `Marker`.
  - 첨부(Attachment): `Item variant="outline" size="tiny"`.
  - 인용 번호(Inline Citation): 화면에 안 보이는 "출처" 글자를 담은 `Chip`.
  - 입력창: `PromptInput`. 첨부는 `PromptInput.Attach` 나 `PromptInput.ActionMenu`, 웹 검색은 `PromptInput.Tool`.
- **알아둘 것.**
  - Thread 의 제목은 `InlineField` 라 누르거나 메뉴의 이름 바꾸기로 고칩니다.
  - Thread 의 마지막 답은 "다시 맞추는 중" 으로 시작해 2.4초 뒤에 답이 됩니다. 보낸 메시지도 같은 시간 뒤에 답이 붙습니다.
  - Thread 와 Widget 은 `MessageScroller scrollOnAppend="start"` 라 보낸 질문이 위쪽에 서고 답이 그 아래로 자랍니다. 질문과 답을 한 자식으로 묶어 넘깁니다.
  - 추천 질문 카드는 `onClick` 을 준 `Card` 라 제목이 버튼이 됩니다. 버튼 안에 블록 요소를 넣지 않습니다.
  - Widget 은 `FloatingButton` 을 `Popover.Trigger` 로 쓰고, 스토리에서는 `defaultOpen` 으로 열어 둡니다.
