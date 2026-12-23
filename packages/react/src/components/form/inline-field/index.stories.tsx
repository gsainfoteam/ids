import { useState } from 'react';

import {
  ArchiveBoxIcon,
  EllipsisHorizontalIcon,
  PencilIcon,
  TrashIcon,
} from '@heroicons/react/16/solid';
import { expect, fn } from 'storybook/test';

import { Showcase } from '~story-kit';

import { Button } from '../../action/button';
import { IconButton } from '../../action/icon-button';
import { Card } from '../../data/card';
import { Menu } from '../../overlay/menu';
import { Field } from '../field';

import { InlineField } from '.';

import type { Meta, StoryObj } from '@storybook/react-vite';

const meta = {
  title: 'Form/InlineField',
  component: InlineField,
  tags: ['autodocs'],
  argTypes: {
    defaultValue: { control: 'text' },
    placeholder: { control: 'text' },
    disabled: { control: 'boolean' },
    required: { control: 'boolean' },
    'aria-invalid': { control: 'boolean' },
  },
  args: {
    defaultValue: '새 클라이언트',
    placeholder: '이름 없음',
    'aria-label': '클라이언트 이름',
    onValueChange: fn(),
    onEditingChange: fn(),
  },
} satisfies Meta<typeof InlineField>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Playground: Story = {};

export const Usage: Story = {
  render: () => <InlineField aria-label="클라이언트 이름" defaultValue="새 클라이언트" />,
};

export const Gallery: Story = {
  render: () => (
    <Showcase>
      <Showcase.Section title="States">
        <Showcase.Row label="preview">
          <InlineField aria-label="이름" defaultValue="새 클라이언트" />
        </Showcase.Row>
        <Showcase.Row label="empty">
          <InlineField aria-label="비어 있음" placeholder="이름 없음" />
        </Showcase.Row>
        <Showcase.Row label="invalid">
          <InlineField aria-label="잘못됨" defaultValue="새 클라이언트!" aria-invalid />
        </Showcase.Row>
        <Showcase.Row label="disabled">
          <InlineField aria-label="비활성" defaultValue="새 클라이언트" disabled />
        </Showcase.Row>
        <Showcase.Row label="editing">
          <InlineField aria-label="편집 중" defaultValue="새 클라이언트" defaultEditing />
        </Showcase.Row>
      </Showcase.Section>
      <Showcase.Section
        title="Type"
        description="글자 크기와 굵기는 감싸는 요소를 따릅니다. 편집 중에도 같습니다."
      >
        <Showcase.Row label="h4 bold">
          <h2 className="text-headline-h4-bold">
            <InlineField aria-label="제목" defaultValue="다음 학기 시간표 상담" />
          </h2>
        </Showcase.Row>
        <Showcase.Row label="b2 semibold">
          <p className="text-body-b2-semibold">
            <InlineField aria-label="굵은 글" defaultValue="다음 학기 시간표 상담" />
          </p>
        </Showcase.Row>
        <Showcase.Row label="c1 regular">
          <p className="text-caption-c1-regular">
            <InlineField aria-label="작은 글" defaultValue="다음 학기 시간표 상담" />
          </p>
        </Showcase.Row>
        <Showcase.Row label="long text">
          <div className="w-56">
            <InlineField
              aria-label="긴 글"
              defaultValue="부모보다 긴 글은 끝을 줄임표로 줄여서 보여 줍니다"
            />
          </div>
        </Showcase.Row>
      </Showcase.Section>
    </Showcase>
  ),
};

export const SaveOrCancelTheEdit: Story = {
  render: (args) => (
    <InlineField
      aria-label="클라이언트 이름"
      defaultValue="새 클라이언트"
      onValueChange={args.onValueChange}
    />
  ),
  parameters: {
    docs: {
      description: {
        story:
          '글자를 누르면 전체가 선택된 입력으로 바뀝니다. Enter나 바깥을 누르면 저장하고 Escape는 되돌립니다. onValueChange는 저장할 때 한 번만 불립니다.',
      },
    },
  },
  play: async ({ canvas, args, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: '클라이언트 이름 새 클라이언트' }));
    await userEvent.keyboard('지글');
    await expect(args.onValueChange).not.toHaveBeenCalled();
    await userEvent.keyboard('{Enter}');
    await expect(args.onValueChange).toHaveBeenLastCalledWith('지글');
    await expect(canvas.getByRole('button', { name: '클라이언트 이름 지글' })).toHaveFocus();

    await userEvent.click(canvas.getByRole('button', { name: '클라이언트 이름 지글' }));
    await userEvent.keyboard('버릴 이름{Escape}');
    await expect(canvas.getByRole('button', { name: '클라이언트 이름 지글' })).toHaveFocus();
    await expect(args.onValueChange).toHaveBeenCalledTimes(1);
  },
};

export const RenameACardTitle: Story = {
  render: () => (
    <div className="w-80">
      <Card>
        <Card.Header>
          <Card.Title asChild>
            <h2>
              <InlineField aria-label="클라이언트 이름" defaultValue="새 클라이언트" required />
            </h2>
          </Card.Title>
          <Card.Description>2026년 11월 30일에 만들었어요</Card.Description>
        </Card.Header>
      </Card>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '제목 요소 안에 두면 제목의 글자 모양을 그대로 따릅니다. required 를 주면 빈 이름은 저장되지 않습니다.',
      },
    },
  },
  play: async ({ canvas, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: '클라이언트 이름 새 클라이언트' }));
    await userEvent.clear(canvas.getByRole('textbox', { name: '클라이언트 이름' }));
    await userEvent.keyboard('{Enter}');
    await expect(canvas.getByRole('textbox', { name: '클라이언트 이름' })).toBeInvalid();
    await userEvent.keyboard('{Escape}');
    await expect(canvas.getByRole('heading')).toHaveTextContent('새 클라이언트');
  },
};

export const StartFromAMenu: Story = {
  render: function Render() {
    const [title, setTitle] = useState('다음 학기 시간표 상담');
    const [editing, setEditing] = useState(false);

    return (
      <div className="flex items-center gap-4">
        <InlineField
          aria-label="대화 제목"
          value={title}
          onValueChange={setTitle}
          editing={editing}
          onEditingChange={setEditing}
          required
        />
        <Menu>
          <Menu.Trigger asChild>
            <IconButton
              variant="outline"
              size="tiny"
              aria-label="대화 메뉴"
              icon={<EllipsisHorizontalIcon />}
            />
          </Menu.Trigger>
          <Menu.Content>
            <Menu.Item onClick={() => setEditing(true)}>
              <PencilIcon />
              이름 바꾸기
            </Menu.Item>
            <Menu.Item>
              <ArchiveBoxIcon />
              보관하기
            </Menu.Item>
            <Menu.Item>
              <TrashIcon />
              지우기
            </Menu.Item>
          </Menu.Content>
        </Menu>
      </div>
    );
  },
  parameters: {
    docs: {
      description: {
        story:
          'editing 과 onEditingChange 로 메뉴나 버튼에서 편집을 시작합니다. 메뉴가 닫혀도 포커스는 입력에 있습니다.',
      },
    },
  },
  play: async ({ canvas, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: '대화 메뉴' }));
    await userEvent.click(await canvas.findByRole('menuitem', { name: '이름 바꾸기' }));
    await expect(await canvas.findByRole('textbox', { name: '대화 제목' })).toHaveFocus();
    await userEvent.keyboard('수강 신청 상담{Enter}');
    await expect(
      await canvas.findByRole('button', { name: '대화 제목 수강 신청 상담' }),
    ).toHaveFocus();
  },
};

export const SubmitWithAForm: Story = {
  render: function Render() {
    const [sent, setSent] = useState('');

    return (
      <form
        className="grid w-72 gap-4"
        onSubmit={(event) => {
          event.preventDefault();
          setSent(String(new FormData(event.currentTarget).get('name')));
        }}
      >
        <Field>
          <Field.Label>팀 이름</Field.Label>
          <InlineField name="name" defaultValue="인포팀" required />
        </Field>
        <Button type="submit">저장</Button>
        <output aria-label="보낸 값">{sent}</output>
      </form>
    );
  },
  parameters: {
    docs: {
      description: {
        story:
          'Field 의 라벨과 연결되고 name 으로 저장된 값이 제출됩니다. 편집 중 Enter 는 이름만 저장하고 폼을 보내지 않습니다.',
      },
    },
  },
  play: async ({ canvas, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: '팀 이름 인포팀' }));
    await userEvent.keyboard('지스트 인포팀{Enter}');
    await expect(canvas.getByLabelText('보낸 값')).toHaveTextContent('');
    await userEvent.click(canvas.getByRole('button', { name: '저장' }));
    await expect(canvas.getByLabelText('보낸 값')).toHaveTextContent('지스트 인포팀');
  },
};
