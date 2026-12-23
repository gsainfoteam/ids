import {
  BellAlertIcon,
  GlobeAltIcon,
  HandThumbDownIcon,
  HandThumbUpIcon,
  PlusIcon,
  SparklesIcon,
} from '@heroicons/react/24/outline';

import { Button } from '../../components/action/button';
import { IconToggle } from '../../components/action/icon-toggle';
import { Avatar } from '../../components/data/avatar';
import { Bubble } from '../../components/data/bubble';
import { Chip } from '../../components/data/chip';
import { Item } from '../../components/data/item';
import { ItemGroup } from '../../components/data/item-group';
import { Message } from '../../components/data/message';
import { Table } from '../../components/data/table';
import { toast } from '../../components/feedback/toast';
import { PromptInput } from '../../components/form/prompt-input';
import { Divider } from '../../components/layout/divider';
import { MessageScroller } from '../../components/layout/message-scroller';

import type { Meta, StoryObj } from '@storybook/react-vite';

const meta = {
  title: 'Blocks/Chatbot/Simple',
  globals: { viewport: { value: 'desktop', isRotated: false } },
  tags: ['!autodocs'],
  parameters: { controls: { disable: true }, canvasPadding: false },
} satisfies Meta;

export default meta;

type Story = StoryObj<typeof meta>;

const MENU = [
  { corner: '한식', dishes: '제육볶음, 된장찌개', price: '5,000원' },
  { corner: '양식', dishes: '크림 파스타, 마늘빵', price: '5,500원' },
  { corner: '분식', dishes: '참치김밥, 라면', price: '4,000원' },
];

const SHUTTLES = [
  { id: 'station', route: '광주송정역행', time: '12:20', wait: '6분 뒤' },
  { id: 'campus', route: '교내 순환', time: '12:30', wait: '16분 뒤' },
];

export const PC: Story = {
  render: function Render() {
    const feedback = (
      <Message.Actions>
        <Message.Copy />
        <IconToggle aria-label="좋은 답" icon={<HandThumbUpIcon />} />
        <IconToggle aria-label="아쉬운 답" icon={<HandThumbDownIcon />} />
      </Message.Actions>
    );

    const assistant = (
      <Message.Avatar size="tiny">
        <Avatar.Fallback>
          <SparklesIcon />
        </Avatar.Fallback>
      </Message.Avatar>
    );

    return (
      <div className="flex h-dvh flex-col break-keep">
        <header>
          <Item>
            <Item.Media>
              <Avatar name="GIST 도우미" aria-hidden>
                <Avatar.Fallback>
                  <SparklesIcon />
                </Avatar.Fallback>
              </Avatar>
            </Item.Media>
            <Item.Content>
              <Item.Title asChild>
                <h1>GIST 도우미</h1>
              </Item.Title>
              <Item.Description>학식, 셔틀, 학사 일정을 물어보세요.</Item.Description>
            </Item.Content>
            <Item.Actions>
              <Button variant="outline" size="tiny">
                <PlusIcon />새 대화
              </Button>
            </Item.Actions>
          </Item>
        </header>
        <Divider />

        <div className="flex min-h-0 flex-1 flex-col">
          <MessageScroller aria-label="대화" scrollOnAppend="start">
            <div className="mx-auto flex w-full max-w-2xl flex-col gap-6">
              <Message align="end">
                <Bubble>오늘 학식 뭐야?</Bubble>
              </Message>

              <Message name="GIST 도우미">
                {assistant}
                <p>오늘(10월 1일 수요일) 학생식당 점심이에요. 11시 30분부터 1시 30분까지 열어요.</p>
                <Table aria-label="오늘 점심 메뉴">
                  <Table.Header>
                    <Table.Row>
                      <Table.Head>코너</Table.Head>
                      <Table.Head>메뉴</Table.Head>
                      <Table.Head align="end">가격</Table.Head>
                    </Table.Row>
                  </Table.Header>
                  <Table.Body>
                    {MENU.map((row) => (
                      <Table.Row key={row.corner}>
                        <Table.Cell>{row.corner}</Table.Cell>
                        <Table.Cell>{row.dishes}</Table.Cell>
                        <Table.Cell align="end">{row.price}</Table.Cell>
                      </Table.Row>
                    ))}
                  </Table.Body>
                </Table>
                <p>저녁은 5시 30분부터예요. 오늘 저녁 메뉴도 알려 드릴까요?</p>
                {feedback}
              </Message>
            </div>
            <div className="mx-auto flex w-full max-w-2xl flex-col gap-6">
              <Message align="end">
                <Bubble>학생회관에서 셔틀은 언제 와?</Bubble>
              </Message>

              <Message name="GIST 도우미">
                {assistant}
                <p>학생회관 정류장에 곧 오는 셔틀이에요.</p>
                <ItemGroup variant="separated" size="tiny" aria-label="곧 오는 셔틀">
                  {SHUTTLES.map((shuttle) => (
                    <Item key={shuttle.id}>
                      <Item.Content>
                        <Item.Title>
                          {shuttle.time} {shuttle.route}
                        </Item.Title>
                      </Item.Content>
                      <Item.Actions>
                        <Chip variant="soft" colorScheme="primary">
                          {shuttle.wait}
                        </Chip>
                      </Item.Actions>
                    </Item>
                  ))}
                </ItemGroup>
                <div className="flex">
                  <Button
                    variant="soft"
                    size="tiny"
                    onClick={() => toast.success('12:20 셔틀 5분 전에 알려 드릴게요')}
                  >
                    <BellAlertIcon />
                    5분 전에 알려 주기
                  </Button>
                </div>
                {feedback}
              </Message>
            </div>
          </MessageScroller>
        </div>

        <div className="px-4 pb-4">
          <div className="mx-auto flex w-full max-w-2xl flex-col gap-3">
            <PromptInput aria-label="메시지" onSend={() => {}}>
              <PromptInput.Input
                aria-label="GIST 도우미에게 묻기"
                placeholder="학사 일정, 장학금, 셔틀버스… 무엇이든 물어보세요"
              />
              <PromptInput.ActionMenu />
              <PromptInput.Tool value="search" icon={<GlobeAltIcon />}>
                웹 검색
              </PromptInput.Tool>
              <PromptInput.Submit aria-label="묻기" />
            </PromptInput>
            <p className="text-caption-c1-regular text-center">
              GIST 도우미는 틀릴 수 있어요. 중요한 일정은 학사 공지로 한 번 더 확인하세요.
            </p>
          </div>
        </div>
      </div>
    );
  },
};
