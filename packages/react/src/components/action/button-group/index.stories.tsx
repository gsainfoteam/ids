import { useState } from 'react';

import {
  ArchiveBoxIcon,
  ArrowUturnLeftIcon,
  ArrowUturnRightIcon,
  ChevronDownIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  ClipboardIcon,
  DocumentDuplicateIcon,
  MinusIcon,
  PlusIcon,
  ScissorsIcon,
  XMarkIcon,
} from '@heroicons/react/16/solid';
import { expect, spyOn, waitFor } from 'storybook/test';

import { Showcase } from '~story-kit';

import { isDevelopment } from '../../../utils/dev';
import { TextField } from '../../form/text-field';
import { Button } from '../button';
import { IconButton } from '../icon-button';

import { ButtonGroup } from '.';

import type { Meta, StoryObj } from '@storybook/react-vite';

const variants = ['solid', 'soft', 'outline', 'ghost', 'glossy'] as const;
const sizes = ['standard', 'tiny'] as const;
const orientations = ['horizontal', 'vertical'] as const;

const meta = {
  title: 'Action/ButtonGroup',
  component: ButtonGroup,
  tags: ['autodocs'],
  argTypes: {
    orientation: { control: 'radio', options: orientations },
    size: { control: 'radio', options: sizes },
    variant: { control: 'radio', options: variants },
  },
  args: {
    'aria-label': '보관함 동작',
    orientation: 'horizontal',
    size: 'standard',
    variant: 'outline',
  },
  render: (args) => (
    <ButtonGroup {...args}>
      <Button>보관</Button>
      <Button>신고</Button>
      <Button>미루기</Button>
    </ButtonGroup>
  ),
} satisfies Meta<typeof ButtonGroup>;

export default meta;
type Story = StoryObj<typeof meta>;

const radii = (element: HTMLElement) => {
  const style = getComputedStyle(element);
  return [
    style.borderStartStartRadius,
    style.borderStartEndRadius,
    style.borderEndEndRadius,
    style.borderEndStartRadius,
  ];
};

export const Playground: Story = {};

export const Usage: Story = {
  render: () => (
    <ButtonGroup variant="outline" aria-label="보관함 동작">
      <Button>보관</Button>
      <Button>신고</Button>
      <Button>미루기</Button>
    </ButtonGroup>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '바깥 모서리만 둥글고 맞닿는 테두리는 한 줄로 겹칩니다. 포커스한 버튼은 앞으로 나와 링과 테두리가 가려지지 않습니다.',
      },
    },
  },
  play: async ({ canvas, userEvent }) => {
    const [first, middle, last] = canvas.getAllByRole('button');
    await expect(radii(first!)).toEqual(['10px', '0px', '0px', '10px']);
    await expect(radii(middle!)).toEqual(['0px', '0px', '0px', '0px']);
    await expect(radii(last!)).toEqual(['0px', '10px', '10px', '0px']);
    await expect(middle!.getBoundingClientRect().left - first!.getBoundingClientRect().right).toBe(
      -1,
    );
    await userEvent.tab();
    await userEvent.tab();
    await expect(middle).toHaveFocus();
    await expect(getComputedStyle(middle!).zIndex).toBe('30');
    await expect(canvas.getByRole('group')).toHaveAccessibleName('보관함 동작');
  },
};

export const Gallery: Story = {
  render: () => (
    <Showcase>
      <Showcase.Section
        title="Variant"
        description="그룹의 variant와 size는 안의 버튼이 따릅니다. 버튼에 직접 준 값이 이깁니다."
      >
        {variants.map((variant) => (
          <Showcase.Row key={variant} label={variant}>
            <ButtonGroup variant={variant} aria-label={`${variant} 그룹`}>
              <Button>보관</Button>
              <Button>신고</Button>
              <Button>미루기</Button>
            </ButtonGroup>
            <ButtonGroup variant={variant} aria-label="저장">
              <Button>저장</Button>
              <ButtonGroup.Separator />
              <IconButton icon={<ChevronDownIcon />} aria-label="저장 옵션" />
            </ButtonGroup>
          </Showcase.Row>
        ))}
      </Showcase.Section>

      <Showcase.Section title="Size × Orientation">
        <Showcase.Matrix
          rows={sizes}
          columns={orientations}
          render={(size, orientation) =>
            orientation === 'horizontal' ? (
              <ButtonGroup size={size} variant="outline" aria-label={`${size} 확대`}>
                <IconButton icon={<MinusIcon />} aria-label="줄이기" />
                <Button>100%</Button>
                <IconButton icon={<PlusIcon />} aria-label="늘리기" />
              </ButtonGroup>
            ) : (
              <ButtonGroup
                size={size}
                orientation="vertical"
                variant="outline"
                aria-label={`${size} 정렬`}
              >
                <Button>위</Button>
                <Button>가운데</Button>
                <Button>아래</Button>
              </ButtonGroup>
            )
          }
        />
      </Showcase.Section>

      <Showcase.Section
        title="Composition"
        description="그룹 안의 그룹은 간격을 두고 떨어지고, 각 그룹은 붙은 채로 남습니다. TextField 도 outline 컨트롤처럼 테두리를 이어 붙입니다."
      >
        <Showcase.Row label="nested">
          <ButtonGroup variant="outline" aria-label="편집">
            <ButtonGroup aria-label="클립보드">
              <IconButton icon={<ScissorsIcon />} aria-label="잘라내기" />
              <IconButton icon={<DocumentDuplicateIcon />} aria-label="복사" />
              <IconButton icon={<ClipboardIcon />} aria-label="붙여넣기" />
            </ButtonGroup>
            <ButtonGroup aria-label="기록">
              <IconButton icon={<ArrowUturnLeftIcon />} aria-label="실행 취소" />
              <IconButton icon={<ArrowUturnRightIcon />} aria-label="다시 실행" />
            </ButtonGroup>
          </ButtonGroup>
        </Showcase.Row>
        <Showcase.Row label="text + field">
          <div className="grid w-80">
            <ButtonGroup aria-label="주소">
              <TextField aria-label="도메인" placeholder="example.com">
                <span>https://</span>
              </TextField>
              <Button variant="outline">이동</Button>
            </ButtonGroup>
          </div>
        </Showcase.Row>
        <Showcase.Row label="spaced in a div">
          <ButtonGroup variant="outline" aria-label="필터">
            <div className="flex gap-2">
              <Button>전체</Button>
              <Button>읽지 않음</Button>
              <Button>
                <ArchiveBoxIcon />
                보관함
              </Button>
            </div>
          </ButtonGroup>
        </Showcase.Row>
        <Showcase.Row label="toolbar">
          <ButtonGroup variant="outline" aria-label="사진 보기">
            <div className="flex gap-1">
              <IconButton icon={<ChevronLeftIcon />} aria-label="이전 사진" />
              <Button>
                <span className="tabular-nums">3 / 12</span>
              </Button>
              <IconButton icon={<ChevronRightIcon />} aria-label="다음 사진" />
              <ButtonGroup.Separator />
              <IconButton icon={<XMarkIcon />} aria-label="닫기" />
            </div>
          </ButtonGroup>
        </Showcase.Row>
        <Showcase.Row label="rtl">
          <div dir="rtl">
            <ButtonGroup variant="outline" aria-label="오른쪽에서 왼쪽">
              <Button>첫째</Button>
              <Button>둘째</Button>
              <Button>셋째</Button>
            </ButtonGroup>
          </div>
        </Showcase.Row>
        <Showcase.Row label="disabled">
          <ButtonGroup variant="outline" aria-label="일부 비활성">
            <Button>보관</Button>
            <Button disabled>신고</Button>
            <Button>미루기</Button>
          </ButtonGroup>
        </Showcase.Row>
      </Showcase.Section>
    </Showcase>
  ),
};

export const SetSizeAndVariantForEveryButton: Story = {
  render: () => (
    <ButtonGroup size="tiny" variant="outline" aria-label="확대">
      <IconButton icon={<MinusIcon />} aria-label="줄이기" />
      <Button>100%</Button>
      <Button variant="solid" size="standard">
        맞춤
      </Button>
    </ButtonGroup>
  ),
  parameters: {
    docs: {
      description: {
        story:
          'size와 variant는 Context로 안의 버튼에 내려갑니다. 버튼에 직접 준 값이 그룹 값보다 앞섭니다.',
      },
    },
  },
  play: async ({ canvas }) => {
    const minus = canvas.getByRole('button', { name: '줄이기' });
    await expect(minus).toHaveAttribute('data-size', 'tiny');
    await expect(minus).toHaveAttribute('data-variant', 'outline');
    await expect(canvas.getByRole('button', { name: '100%' })).toHaveAttribute(
      'data-variant',
      'outline',
    );
    const own = canvas.getByRole('button', { name: '맞춤' });
    await expect(own).toHaveAttribute('data-size', 'standard');
    await expect(own).toHaveAttribute('data-variant', 'solid');
  },
};

export const BuildASplitButton: Story = {
  render: () => (
    <ButtonGroup variant="solid" aria-label="저장">
      <Button>저장</Button>
      <ButtonGroup.Separator />
      <IconButton icon={<ChevronDownIcon />} aria-label="저장 옵션" />
    </ButtonGroup>
  ),
  parameters: {
    docs: {
      description: {
        story:
          'Separator는 채운 버튼 사이에 선을 긋습니다. outline은 테두리가 이미 있어 없어도 됩니다. 스크린 리더에는 구분선으로 읽힙니다.',
      },
    },
  },
  play: async ({ canvas }) => {
    const separator = canvas.getByRole('separator');
    await expect(separator).toHaveAttribute('aria-orientation', 'vertical');
    const save = canvas.getByRole('button', { name: '저장' });
    const more = canvas.getByRole('button', { name: '저장 옵션' });
    await expect(separator.getBoundingClientRect().width).toBe(1);
    await expect(more.getBoundingClientRect().left - save.getBoundingClientRect().right).toBe(-1);
  },
};

export const BuildAToolbar: Story = {
  render: () => (
    <ButtonGroup variant="outline" aria-label="사진 보기">
      <div className="flex gap-1">
        <IconButton icon={<ChevronLeftIcon />} aria-label="이전 사진" />
        <IconButton icon={<ChevronRightIcon />} aria-label="다음 사진" />
        <ButtonGroup.Separator />
        <IconButton icon={<XMarkIcon />} aria-label="닫기" />
      </div>
    </ButtonGroup>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '버튼을 띄우려면 그룹 안에 앱의 레이아웃 div 를 두고 간격을 줍니다. 그룹은 직계 자식만 이어 붙이므로 div 안의 버튼은 각자 모서리를 지킵니다. Separator 는 버튼 높이만큼 선을 긋습니다.',
      },
    },
  },
  play: async ({ canvas }) => {
    const line = canvas.getByRole('separator').getBoundingClientRect();
    const close = canvas.getByRole('button', { name: '닫기' }).getBoundingClientRect();
    await expect(line.width).toBe(1);
    await expect(line.height).toBe(close.height);
  },
};

export const LabelledSeparator: Story = {
  argTypes: { separator: { control: 'radio', options: ['semantic', 'decorative'] } },
  args: { separator: 'semantic' },
  parameters: {
    docs: {
      description: {
        story: '구분선에 문구를 넣어 두 동작을 구분합니다. separator를 decorative로 설정하면 보조 기술에서 구분선을 숨깁니다.',
      },
    },
  },
  render: ({ separator }) => (
    <ButtonGroup
      orientation="vertical"
      variant="outline"
      separator={separator}
      aria-label="파일 동작"
    >
      <Button>저장</Button>
      <ButtonGroup.Separator>또는</ButtonGroup.Separator>
      <Button>삭제</Button>
    </ButtonGroup>
  ),
  play: async ({ args, canvas }) => {
    await expect(canvas.getByText('또는')).toBeVisible();
    if (args.separator === 'decorative') {
      await expect(canvas.queryByRole('separator')).toBeNull();
    } else {
      await expect(canvas.getByRole('separator')).toHaveAttribute('aria-orientation', 'horizontal');
    }
  },
};

export const RightToLeft: Story = {
  tags: ['verification'],
  render: () => (
    <div dir="rtl">
      <ButtonGroup variant="outline" aria-label="오른쪽에서 왼쪽">
        <Button>첫째</Button>
        <Button>둘째</Button>
      </ButtonGroup>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story:
          '모서리는 논리 속성으로 깎여서 오른쪽에서 왼쪽으로 쓰는 화면에서도 바깥쪽이 둥급니다.',
      },
    },
  },
  play: async ({ canvas }) => {
    const first = canvas.getByRole('button', { name: '첫째' });
    await expect(getComputedStyle(first).borderTopRightRadius).toBe('10px');
    await expect(getComputedStyle(first).borderTopLeftRadius).toBe('0px');
  },
};

export const DevelopmentWarnings: Story = {
  tags: ['verification'],
  render: function Render() {
    const [shown, setShown] = useState(false);

    return (
      <div className="flex flex-col items-start gap-3">
        <Button variant="outline" onClick={() => setShown(true)}>
          이름 없는 그룹 보기
        </Button>
        {shown && (
          <ButtonGroup variant="outline">
            <Button>가</Button>
            <Button>나</Button>
          </ButtonGroup>
        )}
      </div>
    );
  },
  parameters: {
    docs: {
      description: {
        story:
          '개발 모드에서는 aria-label도 aria-labelledby도 없는 바깥 그룹을 콘솔에 알립니다. 이름이 없으면 스크린 리더는 "그룹" 이라고만 읽습니다.',
      },
    },
  },
  play: async ({ canvas, userEvent }) => {
    const warn = spyOn(console, 'warn').mockImplementation(() => {});
    await userEvent.click(canvas.getByRole('button', { name: '이름 없는 그룹 보기' }));
    await expect(canvas.getByRole('group')).toBeVisible();
    if (isDevelopment)
      await waitFor(() =>
        expect(warn).toHaveBeenCalledWith(expect.stringContaining('ButtonGroup: add aria-label')),
      );
    warn.mockRestore();
  },
};
