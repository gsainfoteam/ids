import { useState } from 'react';

import {
  ChatBubbleLeftRightIcon,
  HashtagIcon,
  PhotoIcon,
  UserPlusIcon,
} from '@heroicons/react/24/outline';

import { Button } from '../../components/action/button';
import { IconButton } from '../../components/action/icon-button';
import { Avatar } from '../../components/data/avatar';
import { AvatarGroup } from '../../components/data/avatar-group';
import { Bubble } from '../../components/data/bubble';
import { Chip } from '../../components/data/chip';
import { Item } from '../../components/data/item';
import { Message } from '../../components/data/message';
import { MessageGroup } from '../../components/data/message-group';
import { Marker } from '../../components/feedback/marker';
import { PromptInput } from '../../components/form/prompt-input';
import { Divider } from '../../components/layout/divider';
import { MessageScroller } from '../../components/layout/message-scroller';

import type { Meta, StoryObj } from '@storybook/react-vite';

const meta = {
  title: 'Blocks/Chat/Channel',
  globals: { viewport: { value: 'desktop', isRotated: false } },
  tags: ['!autodocs'],
  parameters: { controls: { disable: true }, canvasPadding: false },
} satisfies Meta;

export default meta;

type Story = StoryObj<typeof meta>;

const ME = '김지수';

type Sent = {
  id: string;
  text: string;
  time: Date;
  unread?: number;
  replies?: number;
  reaction?: { emoji: string; count: number };
  attachments?: { name: string; size: string }[];
};

type Turn = { id: string; author: string; messages: Sent[] };

const DAYS: { day: string; date: string; turns: Turn[] }[] = [
  {
    day: '어제',
    date: '2026-09-29',
    turns: [
      {
        id: 't1',
        author: '박서연',
        messages: [
          {
            id: 'm1',
            text: '부스 배치도 나왔어요! 우리는 B-4 자리예요.',
            time: new Date('2026-09-29T16:12:00+09:00'),
            attachments: [{ name: '광장 배치도.png', size: '1.2MB' }],
          },
          {
            id: 'm2',
            text: '전기가 들어와서 모니터 두 대까지 놓을 수 있대요.',
            time: new Date('2026-09-29T16:12:00+09:00'),
          },
        ],
      },
      {
        id: 't2',
        author: '이도윤',
        messages: [
          {
            id: 'm3',
            text: '좋다! 데모는 Ziggle 새 게시판으로 가요.',
            time: new Date('2026-09-29T16:20:00+09:00'),
            replies: 3,
          },
        ],
      },
    ],
  },
  {
    day: '오늘',
    date: '2026-09-30',
    turns: [
      {
        id: 't3',
        author: ME,
        messages: [
          {
            id: 'm4',
            text: '금요일 회의 전에 굿즈 시안 한번 봐 주세요.',
            time: new Date('2026-09-30T10:02:00+09:00'),
            unread: 1,
          },
          {
            id: 'm5',
            text: '스티커 두 종류랑 키링 하나예요.',
            time: new Date('2026-09-30T10:02:00+09:00'),
            unread: 1,
          },
        ],
      },
      {
        id: 't4',
        author: '정예린',
        messages: [
          {
            id: 'm6',
            text: '키링 너무 귀여워요. 스티커는 두 번째가 더 좋아요.',
            time: new Date('2026-09-30T10:15:00+09:00'),
            reaction: { emoji: '🥹', count: 2 },
          },
        ],
      },
    ],
  },
];

const sizeOf = (file: File) => `${Math.ceil(file.size / 1024)}KB`;

const MEMBERS = ['김지수', '박서연', '이도윤', '정예린', '최하준'];

export const PC: Story = {
  render: function Render() {
    const [sent, setSent] = useState<Sent[]>([]);

    const send = ({ text, files }: PromptInput.Message) =>
      setSent([
        ...sent,
        {
          id: `sent-${sent.length}`,
          text: text.trim(),
          attachments: files.map((file) => ({ name: file.name, size: sizeOf(file) })),
          time: new Date(),
          unread: MEMBERS.length - 1,
        },
      ]);

    return (
      <div className="flex h-dvh flex-col break-keep">
        <header>
          <Item>
            <Item.Media variant="soft">
              <HashtagIcon />
            </Item.Media>
            <Item.Content>
              <Item.Title asChild>
                <h1>프론트엔드</h1>
              </Item.Title>
              <Item.Description>Ziggle 과 IDS 이야기</Item.Description>
            </Item.Content>
            <Item.Actions>
              <AvatarGroup size="tiny" aria-label={`멤버 ${MEMBERS.length}명`}>
                {MEMBERS.map((member) => (
                  <Avatar key={member} name={member} />
                ))}
                <AvatarGroup.Overflow max={3} />
              </AvatarGroup>
              <IconButton variant="outline" aria-label="멤버 초대" icon={<UserPlusIcon />} />
            </Item.Actions>
          </Item>
        </header>
        <Divider />

        <div className="flex min-h-0 flex-1 flex-col">
          <MessageScroller aria-label="#프론트엔드 대화">
            {DAYS.map(({ day, date, turns }) => (
              <div key={day} className="mx-auto flex w-full max-w-3xl flex-col gap-6">
                <Marker variant="separator">
                  <time dateTime={date}>{day}</time>
                </Marker>
                {turns.map(({ id, author, messages }) => (
                  <MessageGroup
                    key={id}
                    align={author === ME ? 'end' : 'start'}
                    aria-label={`${author}의 메시지`}
                  >
                    {messages.map((message) => (
                      <Message
                        key={message.id}
                        name={author === ME ? undefined : author}
                        time={message.time}
                        unread={message.unread}
                      >
                        {author !== ME && <Message.Avatar />}
                        <Bubble variant={author === ME ? 'solid' : 'soft'}>
                          {message.text}
                          {message.reaction && (
                            <Bubble.Reactions>
                              <Chip>
                                <Chip.Icon aria-hidden={false}>{message.reaction.emoji}</Chip.Icon>
                                {message.reaction.count}
                              </Chip>
                            </Bubble.Reactions>
                          )}
                        </Bubble>
                        {message.attachments?.map((attachment) => (
                          <Item key={attachment.name} variant="outline" size="tiny">
                            <Item.Media variant="soft">
                              <PhotoIcon />
                            </Item.Media>
                            <Item.Content>
                              <Item.Title>{attachment.name}</Item.Title>
                              <Item.Description>{attachment.size}</Item.Description>
                            </Item.Content>
                          </Item>
                        ))}
                        {message.replies && (
                          <Message.Actions>
                            <Button>
                              <ChatBubbleLeftRightIcon />
                              답글 {message.replies}개
                            </Button>
                          </Message.Actions>
                        )}
                      </Message>
                    ))}
                  </MessageGroup>
                ))}
              </div>
            ))}
            {sent.map((message) => (
              <div key={message.id} className="mx-auto w-full max-w-3xl">
                <Message align="end" time={message.time} unread={message.unread}>
                  {message.text !== '' && <Bubble variant="solid">{message.text}</Bubble>}
                  {message.attachments?.map((attachment) => (
                    <Item key={attachment.name} variant="outline" size="tiny">
                      <Item.Media variant="soft">
                        <PhotoIcon />
                      </Item.Media>
                      <Item.Content>
                        <Item.Title>{attachment.name}</Item.Title>
                        <Item.Description>{attachment.size}</Item.Description>
                      </Item.Content>
                    </Item>
                  ))}
                </Message>
              </div>
            ))}
          </MessageScroller>
        </div>

        <div className="px-4 pb-4">
          <div className="mx-auto flex w-full max-w-3xl flex-col gap-3">
            <Marker size="tiny" aria-busy>
              이도윤님이 입력하고 있어요
            </Marker>
            <PromptInput aria-label="#프론트엔드에 메시지 보내기" onSend={send}>
              <PromptInput.Input placeholder="#프론트엔드에 메시지 보내기" minRows={1} />
              <PromptInput.Attach />
            </PromptInput>
          </div>
        </div>
      </div>
    );
  },
};
