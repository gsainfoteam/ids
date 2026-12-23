import { expect } from 'storybook/test';

import { Showcase } from '~story-kit';

import { Divider } from '../../layout/divider';
import { Link } from '../../typography/link';
import { Card } from '../card';
import { Chip } from '../chip';

import { DataList } from '.';

import type { Meta, StoryObj } from '@storybook/react-vite';

const sizes = ['standard', 'tiny'] as const;
const orientations = ['horizontal', 'vertical'] as const;
const aligns = ['start', 'end'] as const;

const meta = {
  title: 'Data/DataList',
  component: DataList,
  tags: ['autodocs'],
  argTypes: {
    orientation: { control: 'radio', options: orientations },
    align: { control: 'radio', options: aligns },
    size: { control: 'radio', options: sizes },
  },
  args: { orientation: 'horizontal', align: 'start', size: 'standard' },
} satisfies Meta<typeof DataList>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Playground: Story = {
  render: (args) => (
    <div className="w-80">
      <DataList {...args}>
        <DataList.Item>
          <DataList.Label>날짜</DataList.Label>
          <DataList.Value>10월 2일 금요일</DataList.Value>
        </DataList.Item>
        <DataList.Item>
          <DataList.Label>모이는 장소</DataList.Label>
          <DataList.Value>학생회관 1층</DataList.Value>
        </DataList.Item>
      </DataList>
    </div>
  ),
};

export const Usage: Story = {
  render: () => (
    <div className="w-80">
      <DataList>
        <DataList.Item>
          <DataList.Label>날짜</DataList.Label>
          <DataList.Value>10월 2일 금요일</DataList.Value>
        </DataList.Item>
        <DataList.Item>
          <DataList.Label>모이는 장소</DataList.Label>
          <DataList.Value>학생회관 1층</DataList.Value>
        </DataList.Item>
      </DataList>
    </div>
  ),
};

export const Gallery: Story = {
  render: () => (
    <Showcase>
      <Showcase.Section title="Orientation × Size">
        <Showcase.Matrix
          rows={sizes}
          columns={orientations}
          render={(size, orientation) => (
            <div className="w-72">
              <DataList size={size} orientation={orientation}>
                <DataList.Item>
                  <DataList.Label>날짜</DataList.Label>
                  <DataList.Value>10월 2일 금요일</DataList.Value>
                </DataList.Item>
                <DataList.Item>
                  <DataList.Label>모이는 장소</DataList.Label>
                  <DataList.Value>학생회관 1층</DataList.Value>
                </DataList.Item>
              </DataList>
            </div>
          )}
        />
      </Showcase.Section>
      <Showcase.Section title="Align">
        {aligns.map((align) => (
          <Showcase.Row key={align} label={align}>
            <div className="w-72">
              <DataList align={align}>
                <DataList.Item>
                  <DataList.Label>상품 금액</DataList.Label>
                  <DataList.Value>32,000원</DataList.Value>
                </DataList.Item>
                <DataList.Item>
                  <DataList.Label>배송비</DataList.Label>
                  <DataList.Value>무료</DataList.Value>
                </DataList.Item>
              </DataList>
            </div>
          </Showcase.Row>
        ))}
      </Showcase.Section>
      <Showcase.Section
        title="Content"
        description="이름 열은 가장 긴 이름에 맞추고 전체의 40%를 넘지 않습니다. 긴 값은 값 열 안에서 줄을 바꿉니다."
      >
        <Showcase.Row label="long name and value">
          <div className="w-72">
            <DataList>
              <DataList.Item>
                <DataList.Label>로그인 후 돌아갈 주소와 로그아웃 주소</DataList.Label>
                <DataList.Value>
                  https://idp.gistory.me/authorize/callback/very-long-path-segment
                </DataList.Value>
              </DataList.Item>
              <DataList.Item>
                <DataList.Label>상태</DataList.Label>
                <DataList.Value>
                  <Chip size="tiny" colorScheme="success">
                    사용 중
                  </Chip>
                </DataList.Value>
              </DataList.Item>
            </DataList>
          </div>
        </Showcase.Row>
        <Showcase.Row label="several values">
          <div className="w-72">
            <DataList>
              <DataList.Item>
                <DataList.Label>관리자</DataList.Label>
                <DataList.Value>김지수</DataList.Value>
                <DataList.Value>박서준</DataList.Value>
              </DataList.Item>
              <DataList.Item>
                <DataList.Label>만든 날</DataList.Label>
                <DataList.Value>2026년 3월 2일</DataList.Value>
              </DataList.Item>
            </DataList>
          </div>
        </Showcase.Row>
      </Showcase.Section>
    </Showcase>
  ),
};

export const SummarizeAnOrder: Story = {
  render: () => (
    <div className="w-80">
      <Card>
        <Card.Header>
          <Card.Title>주문 금액</Card.Title>
        </Card.Header>
        <Card.Content>
          <div className="grid gap-3">
            <DataList align="end">
              <DataList.Item>
                <DataList.Label>상품 금액</DataList.Label>
                <DataList.Value>32,000원</DataList.Value>
              </DataList.Item>
              <DataList.Item>
                <DataList.Label>배송비</DataList.Label>
                <DataList.Value>무료</DataList.Value>
              </DataList.Item>
            </DataList>
            <Divider />
            <DataList align="end">
              <DataList.Item>
                <DataList.Label>결제 금액</DataList.Label>
                <DataList.Value>
                  <span className="text-body-b2-semibold">32,000원</span>
                </DataList.Value>
              </DataList.Item>
            </DataList>
          </div>
        </Card.Content>
      </Card>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story:
          'align="end" 는 값을 끝에 붙여 금액의 자릿수를 맞춥니다. 합계는 Divider 아래에 DataList 를 하나 더 둡니다.',
      },
    },
  },
};

export const ShowTheDetailsOfOneThing: Story = {
  render: () => (
    <div className="w-96">
      <DataList aria-label="클라이언트 정보">
        <DataList.Item>
          <DataList.Label>클라이언트 ID</DataList.Label>
          <DataList.Value>ziggle-2026</DataList.Value>
        </DataList.Item>
        <DataList.Item>
          <DataList.Label>상태</DataList.Label>
          <DataList.Value>
            <Chip size="tiny" colorScheme="success">
              사용 중
            </Chip>
          </DataList.Value>
        </DataList.Item>
        <DataList.Item>
          <DataList.Label>돌아갈 주소</DataList.Label>
          <DataList.Value>
            <Link href="https://ziggle.gistory.me">ziggle.gistory.me</Link>
          </DataList.Value>
          <DataList.Value>
            <Link href="https://gistory.me">gistory.me</Link>
          </DataList.Value>
        </DataList.Item>
      </DataList>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story:
          'Value 에는 글자 말고 Chip 이나 Link 도 넣습니다. 한 이름에 값이 여럿이면 Value 를 이어서 둡니다.',
      },
    },
  },
  play: async ({ canvas }) => {
    await expect(canvas.getAllByRole('term')).toHaveLength(3);
    await expect(canvas.getAllByRole('definition')).toHaveLength(4);
  },
};

export const StackEachValueUnderItsName: Story = {
  render: () => (
    <div className="w-64">
      <DataList orientation="vertical">
        <DataList.Item>
          <DataList.Label>소개</DataList.Label>
          <DataList.Value>GIST 학생들이 공지와 행사를 함께 보는 게시판이에요.</DataList.Value>
        </DataList.Item>
        <DataList.Item>
          <DataList.Label>문의</DataList.Label>
          <DataList.Value>인포팀에 메일을 보내 주세요.</DataList.Value>
        </DataList.Item>
      </DataList>
    </div>
  ),
  parameters: {
    docs: {
      description: {
        story: '값이 문장이거나 자리가 좁으면 orientation="vertical" 로 값을 이름 아래에 둡니다.',
      },
    },
  },
};

export const RightToLeft: Story = {
  tags: ['verification'],
  render: () => (
    <div dir="rtl" className="w-72">
      <DataList align="end">
        <DataList.Item>
          <DataList.Label>المجموع</DataList.Label>
          <DataList.Value>32,000</DataList.Value>
        </DataList.Item>
      </DataList>
    </div>
  ),
  play: async ({ canvas }) => {
    const label = canvas.getByRole('term').getBoundingClientRect();
    const value = canvas.getByRole('definition').getBoundingClientRect();
    await expect(label.left).toBeGreaterThanOrEqual(value.right);
  },
};
