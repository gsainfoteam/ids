import { useState } from 'react';

import {
  ChatBubbleOvalLeftEllipsisIcon,
  SparklesIcon,
  XMarkIcon,
} from '@heroicons/react/24/outline';

import { FloatingButton } from '../../components/action/floating-button';
import { IconButton } from '../../components/action/icon-button';
import { Avatar } from '../../components/data/avatar';
import { Bubble } from '../../components/data/bubble';
import { Card } from '../../components/data/card';
import { Chip } from '../../components/data/chip';
import { ChipGroup } from '../../components/data/chip-group';
import { Item } from '../../components/data/item';
import { Message } from '../../components/data/message';
import { Skeleton } from '../../components/feedback/skeleton';
import { PromptInput } from '../../components/form/prompt-input';
import { AspectRatio } from '../../components/layout/aspect-ratio';
import { Divider } from '../../components/layout/divider';
import { MessageScroller } from '../../components/layout/message-scroller';
import { Popover } from '../../components/overlay/popover';

import type { Meta, StoryObj } from '@storybook/react-vite';

const meta = {
  title: 'Blocks/Chatbot/Widget',
  globals: { viewport: { value: 'desktop', isRotated: false } },
  tags: ['!autodocs'],
  parameters: { controls: { disable: true }, canvasPadding: false },
} satisfies Meta;

export default meta;

type Story = StoryObj<typeof meta>;

const QUICK_REPLIES = ['비밀번호를 잊었어요', '계정이 잠겼어요', '사람과 이야기할래요'];

export const PC: Story = {
  render: function Render() {
    const [asked, setAsked] = useState<string[]>([QUICK_REPLIES[0]]);

    const ask = (text: string) => setAsked([...asked, text]);

    const bot = (
      <Message.Avatar size="tiny">
        <Avatar.Fallback>
          <SparklesIcon />
        </Avatar.Fallback>
      </Message.Avatar>
    );

    return (
      <div className="min-h-dvh break-keep">
        <main className="mx-auto flex w-full max-w-5xl flex-col gap-6 px-4 py-10 sm:px-6">
          <div className="w-fit">
            <Skeleton>
              <h1 className="text-headline-h3-bold">이번 학기 공지</h1>
            </Skeleton>
          </div>
          <Skeleton>
            <p className="text-body-b3-regular">
              수강 신청은 9월 1일 오전 10시에 열립니다. 신청 전에 졸업 요건과 선수 과목을 확인하고,
              시간표가 겹치지 않는지 미리 살펴 두세요.
            </p>
          </Skeleton>
          <div className="grid gap-4 sm:grid-cols-3">
            <AspectRatio ratio={16 / 9}>
              <Skeleton asChild>
                <Card>
                  <Card.Title>수강 신청</Card.Title>
                </Card>
              </Skeleton>
            </AspectRatio>
            <AspectRatio ratio={16 / 9}>
              <Skeleton asChild>
                <Card>
                  <Card.Title>장학금 안내</Card.Title>
                </Card>
              </Skeleton>
            </AspectRatio>
            <AspectRatio ratio={16 / 9}>
              <Skeleton asChild>
                <Card>
                  <Card.Title>동아리 모집</Card.Title>
                </Card>
              </Skeleton>
            </AspectRatio>
          </div>
        </main>

        <Popover defaultOpen>
          <Popover.Trigger asChild>
            <FloatingButton aria-label="인포팀 도우미에게 묻기">
              <ChatBubbleOvalLeftEllipsisIcon />
            </FloatingButton>
          </Popover.Trigger>
          <Popover.Content side="top" align="end">
            <div className="flex w-80 flex-col gap-3 sm:w-96">
              <div className="flex items-center gap-2">
                <div className="min-w-0 flex-1">
                  <Item size="tiny">
                    <Item.Media>
                      <Avatar name="인포팀 도우미" size="tiny" aria-hidden>
                        <Avatar.Fallback>
                          <SparklesIcon />
                        </Avatar.Fallback>
                      </Avatar>
                    </Item.Media>
                    <Item.Content>
                      <Item.Title asChild>
                        <h2>인포팀 도우미</h2>
                      </Item.Title>
                      <Item.Description>
                        보통 바로 답해요 · 사람은 평일 9시부터 6시
                      </Item.Description>
                    </Item.Content>
                  </Item>
                </div>
                <Popover.Close asChild>
                  <IconButton
                    variant="outline"
                    size="tiny"
                    aria-label="닫기"
                    icon={<XMarkIcon />}
                  />
                </Popover.Close>
              </div>
              <Divider />

              <div className="flex h-80 flex-col">
                <MessageScroller aria-label="대화" scrollOnAppend="start">
                  <Message name="인포팀 도우미">
                    {bot}
                    <Bubble>안녕하세요. 인포팀 서비스를 쓰다 막힌 곳이 있으면 물어보세요.</Bubble>
                    <ChipGroup size="tiny" aria-label="자주 묻는 것">
                      {QUICK_REPLIES.map((reply) => (
                        <Chip key={reply} onClick={() => ask(reply)}>
                          {reply}
                        </Chip>
                      ))}
                    </ChipGroup>
                  </Message>
                  {asked.map((text, index) => (
                    <div key={`${text}-${index}`} className="flex flex-col gap-4">
                      <Message align="end">
                        <Bubble variant="solid">{text}</Bubble>
                      </Message>
                      <Message name="인포팀 도우미">
                        {bot}
                        <Bubble>
                          로그인 화면의 비밀번호 찾기에서 GIST 메일로 재설정 링크를 받을 수 있어요.
                          링크가 오지 않으면 스팸함을 봐 주세요.
                        </Bubble>
                      </Message>
                    </div>
                  ))}
                </MessageScroller>
              </div>

              <PromptInput size="tiny" aria-label="메시지" onSend={({ text }) => ask(text.trim())}>
                <PromptInput.Input placeholder="메시지를 적어 주세요" minRows={1} />
              </PromptInput>
              <p className="text-caption-c1-regular text-center">인포팀이 운영해요</p>
            </div>
          </Popover.Content>
        </Popover>
      </div>
    );
  },
};
