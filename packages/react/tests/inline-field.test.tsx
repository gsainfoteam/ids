import { useState } from 'react';

import { expect, test, vi } from 'vitest';
import { page, userEvent } from 'vitest/browser';
import { render } from 'vitest-browser-react';

import { Dialog, Field, InlineField } from '../src';

const preview = (value: string) => page.getByRole('button', { name: `이름 ${value}`, exact: true });
const input = () => page.getByRole('textbox', { name: '이름' });

test('typing reports nothing until Enter saves it once', async () => {
  const onValueChange = vi.fn();
  await render(<InlineField aria-label="이름" defaultValue="a" onValueChange={onValueChange} />);
  await userEvent.click(preview('a'));
  await expect.element(input()).toHaveFocus();
  await userEvent.keyboard('bcd');
  expect(onValueChange).not.toHaveBeenCalled();
  await userEvent.keyboard('{Enter}');
  await expect.element(preview('bcd')).toHaveFocus();
  expect(onValueChange).toHaveBeenCalledExactlyOnceWith('bcd');
});

test('saving the same text reports nothing', async () => {
  const onValueChange = vi.fn();
  await render(<InlineField aria-label="이름" defaultValue="a" onValueChange={onValueChange} />);
  await userEvent.click(preview('a'));
  await userEvent.keyboard('{Enter}');
  await expect.element(preview('a')).toHaveFocus();
  expect(onValueChange).not.toHaveBeenCalled();
});

test('a press outside saves and leaves focus where the press put it', async () => {
  const onValueChange = vi.fn();
  const onBlur = vi.fn();
  await render(
    <>
      <InlineField
        aria-label="이름"
        defaultValue="a"
        onValueChange={onValueChange}
        onBlur={onBlur}
      />
      <input aria-label="다음" />
    </>,
  );
  await userEvent.click(preview('a'));
  expect(onBlur).not.toHaveBeenCalled();
  await userEvent.keyboard('b');
  await userEvent.click(page.getByRole('textbox', { name: '다음' }));
  await expect.element(preview('b')).toBeVisible();
  await expect.element(page.getByRole('textbox', { name: '다음' })).toHaveFocus();
  expect(onValueChange).toHaveBeenCalledExactlyOnceWith('b');
  expect(onBlur).toHaveBeenCalledOnce();
});

test('Escape drops the edit and leaves an open dialog open', async () => {
  await render(
    <Dialog defaultOpen>
      <Dialog.Content>
        <Dialog.Title>설정</Dialog.Title>
        <InlineField aria-label="이름" defaultValue="a" />
      </Dialog.Content>
    </Dialog>,
  );
  await userEvent.click(preview('a'));
  await userEvent.keyboard('b{Escape}');
  await expect.element(preview('a')).toHaveFocus();
  await expect.element(page.getByRole('dialog')).toBeVisible();
  await userEvent.keyboard('{Escape}');
  await expect.element(page.getByRole('dialog')).not.toBeInTheDocument();
});

test('an edit that fails native validation stays open on Enter and is dropped on blur', async () => {
  const onValueChange = vi.fn();
  await render(
    <InlineField aria-label="이름" defaultValue="a" required onValueChange={onValueChange} />,
  );
  await userEvent.click(preview('a'));
  await userEvent.clear(input());
  await userEvent.keyboard('{Enter}');
  await expect.element(input()).toHaveFocus();
  await userEvent.keyboard('{Tab}');
  await expect.element(preview('a')).toBeVisible();
  expect(onValueChange).not.toHaveBeenCalled();
});

test('a controlled value the app refuses goes back to the old text', async () => {
  await render(<InlineField aria-label="이름" value="a" onValueChange={() => {}} />);
  await userEvent.click(preview('a'));
  await userEvent.keyboard('b{Enter}');
  await expect.element(preview('a')).toHaveFocus();
});

test('the app starts and ends the edit through editing', async () => {
  function Rename() {
    const [editing, setEditing] = useState(false);
    return (
      <>
        <button onClick={() => setEditing(true)}>바꾸기</button>
        <InlineField
          aria-label="이름"
          defaultValue="a"
          editing={editing}
          onEditingChange={setEditing}
        />
      </>
    );
  }
  await render(<Rename />);
  await userEvent.click(page.getByRole('button', { name: '바꾸기' }));
  await expect.element(input()).toHaveFocus();
  await userEvent.keyboard('b{Enter}');
  await expect.element(preview('b')).toHaveFocus();
});

test('the text does not move or resize when the edit starts', async () => {
  const { container } = await render(
    <h1 className="text-headline-h4-bold">
      <InlineField aria-label="이름" defaultValue="다음 학기 시간표" />
    </h1>,
  );
  const boxOf = (selector: string) => {
    const { x, y, width, height } = container.querySelector(selector)!.getBoundingClientRect();
    return { x, y, width, height };
  };
  const before = boxOf('[data-inline-field] button');
  await userEvent.click(preview('다음 학기 시간표'));
  await expect.element(input()).toHaveFocus();
  expect(boxOf('[data-inline-field] input')).toEqual(before);
  const draft = input().element() as HTMLInputElement;
  expect(getComputedStyle(draft).fontSize).toBe(
    getComputedStyle(container.querySelector('h1')!).fontSize,
  );
  expect(draft.scrollWidth).toBeLessThanOrEqual(draft.clientWidth);
});

test('a form reset restores the default without reporting it', async () => {
  const onValueChange = vi.fn();
  await render(
    <form>
      <InlineField name="n" aria-label="이름" defaultValue="a" onValueChange={onValueChange} />
      <button type="reset">되돌리기</button>
    </form>,
  );
  await userEvent.click(preview('a'));
  await userEvent.keyboard('b{Enter}');
  await userEvent.click(page.getByRole('button', { name: '되돌리기' }));
  await expect.element(preview('a')).toBeVisible();
  expect(onValueChange).toHaveBeenCalledOnce();
});

test('Field turns dirty when the edit is saved, not while typing', async () => {
  const { container } = await render(
    <Field>
      <Field.Label>이름</Field.Label>
      <InlineField name="n" defaultValue="a" />
    </Field>,
  );
  const field = container.querySelector<HTMLElement>('[data-field]')!;
  await userEvent.click(preview('a'));
  await userEvent.keyboard('b');
  await expect.element(field).not.toHaveAttribute('data-dirty');
  await userEvent.keyboard('{Enter}');
  await expect.element(field).toHaveAttribute('data-dirty');
});
