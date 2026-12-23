# Chat

Storybook `Blocks/Chat/*`. 사람끼리 이야기하는 화면입니다. 챗봇은 [Chatbot](../chatbot/README.md) 에 있습니다.

| 구현      | 화면                                                                                           |
| --------- | ---------------------------------------------------------------------------------------------- |
| `Channel` | 동아리 채널. 날짜 구분선, 사람별로 묶은 말풍선, 안 읽은 수, 반응, 첨부 파일, 답글 버튼, 입력 중 표시, 입력창. |

- **쓰인 컴포넌트.** Avatar, AvatarGroup, Bubble, Button, Chip, Divider, IconButton, Item, Marker, Message, MessageGroup, MessageScroller, PromptInput
- **알아둘 것.**
  - 이어 보낸 메시지는 `MessageGroup` 으로 묶습니다. 첫 메시지에만 아바타와 이름이, 마지막 메시지에만 시간이 보입니다. 내 메시지는 `align="end"` 와 `Bubble variant="solid"` 이고 이름을 두지 않습니다.
  - 날짜 구분은 `Marker variant="separator"`, 입력 중 표시는 `Marker aria-busy` 입니다.
  - 메시지를 보내면 목록 끝에 붙습니다. 파일만 보내면 말풍선 없이 파일만 보입니다.
  - 채널 머리는 `Item` 이라, 설명 글자가 흐린 색을 따로 칠하지 않아도 됩니다.
  - 페이지가 `h-dvh` 이고 대화만 `MessageScroller` 에서 스크롤합니다. 입력창은 늘 아래에 있습니다.
  - 입력창은 `PromptInput` 입니다. Enter 로 보내고 Shift+Enter 로 줄을 바꿉니다.
