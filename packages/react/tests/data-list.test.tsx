import { expect, test } from 'vitest';
import { render } from 'vitest-browser-react';

import { DataList } from '../src';

const LONG_VALUE =
  'https://idp.gistory.me/authorize/callback/very-long-path-segment/without-spaces';

const list = (props: DataList.Props) => (
  <div style={{ width: 300 }}>
    <DataList {...props}>
      <DataList.Item>
        <DataList.Label>ID</DataList.Label>
        <DataList.Value>{LONG_VALUE}</DataList.Value>
        <DataList.Value>second</DataList.Value>
      </DataList.Item>
      <DataList.Item>
        <DataList.Label>Meeting place</DataList.Label>
        <DataList.Value>Hall</DataList.Value>
      </DataList.Item>
    </DataList>
  </div>
);

const boxes = (container: HTMLElement, selector: string) =>
  [...container.querySelectorAll(selector)].map((node) => node.getBoundingClientRect());

test('every value starts at one line after the longest name and stays inside the list', async () => {
  const { container } = await render(list({}));
  const values = boxes(container, 'dd');
  const names = boxes(container, 'dt');
  expect(new Set(values.map((box) => box.left)).size).toBe(1);
  expect(values[0]!.left).toBeGreaterThan(names[1]!.right);
  expect(values[1]!.top).toBeGreaterThanOrEqual(values[0]!.bottom);
  expect(container.querySelector('dl')!.scrollWidth).toBeLessThanOrEqual(300);
});

test('align end moves the values and not the names', async () => {
  const { container } = await render(list({ align: 'end' }));
  expect(getComputedStyle(container.querySelector('dd')!).textAlign).toBe('end');
  expect(getComputedStyle(container.querySelector('dt')!).textAlign).toBe('start');
});

test('vertical puts each value under its name and ignores align', async () => {
  const { container } = await render(list({ orientation: 'vertical', align: 'end' }));
  const [value] = boxes(container, 'dd');
  const [name] = boxes(container, 'dt');
  expect(value!.top).toBeGreaterThanOrEqual(name!.bottom);
  expect(value!.left).toBe(name!.left);
  expect(getComputedStyle(container.querySelector('dd')!).textAlign).toBe('start');
});
