'use client';

import { use, useLayoutEffect, useRef, useState, type FocusEvent } from 'react';

import { useControllableState } from '../../../../hooks/use-controllable-state';
import { useInternalFormReset } from '../../../../hooks/use-form-reset';
import { keyHandler } from '../../../../internal/lib/keys';
import { FieldNotifyContext } from '../../field/context';

export type UseInlineFieldOptions = {
  value: string | undefined;
  defaultValue: string | undefined;
  onValueChange?: (value: string) => void;
  editing: boolean | undefined;
  defaultEditing: boolean | undefined;
  onEditingChange?: (editing: boolean) => void;
  disabled: boolean;
};

export function useInternalInlineField({
  value,
  defaultValue = '',
  onValueChange,
  editing: editingProp,
  defaultEditing = false,
  onEditingChange,
  disabled,
}: UseInlineFieldOptions) {
  const [current, setValue] = useControllableState<string>({ value, defaultValue, onValueChange });
  const [wantsEditing, setEditing] = useControllableState({
    value: editingProp,
    defaultValue: defaultEditing,
    onValueChange: onEditingChange,
  });
  const editing = wantsEditing && !disabled;

  const [draft, setDraft] = useState(current);
  const [editingBefore, setEditingBefore] = useState(editing);
  if (editing !== editingBefore) {
    setEditingBefore(editing);
    if (editing) setDraft(current);
  }

  const previewRef = useRef<HTMLButtonElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const wasEditing = useRef(false);
  const focusAlreadyMovedOn = useRef(false);

  useLayoutEffect(() => {
    if (editing) {
      focusAlreadyMovedOn.current = false;
      inputRef.current?.focus({ preventScroll: true });
      inputRef.current?.select();
    } else if (wasEditing.current && !focusAlreadyMovedOn.current)
      previewRef.current?.focus({ preventScroll: true });
    wasEditing.current = editing;
  }, [editing]);

  const notifyField = use(FieldNotifyContext);
  useLayoutEffect(() => {
    notifyField?.();
  }, [notifyField, current, editing]);

  const stop = () => setEditing(false);

  const save = (input: HTMLInputElement) => {
    setValue(input.value);
    stop();
  };

  useInternalFormReset(previewRef, () => {
    setValue(defaultValue, { silent: true });
    stop();
  });

  return {
    value: current,
    draft,
    editing,
    previewRef,
    inputRef,
    start: () => setEditing(true),
    type: setDraft,
    onInputKeyDown: keyHandler<HTMLInputElement>({
      Enter: (event) => {
        if (event.currentTarget.reportValidity()) save(event.currentTarget);
      },
      Escape: stop,
    }),
    onInputBlur: ({ currentTarget }: FocusEvent<HTMLInputElement>) => {
      const onlyTheWindowLostFocus = currentTarget.ownerDocument.activeElement === currentTarget;
      if (onlyTheWindowLostFocus) return;
      focusAlreadyMovedOn.current = true;
      if (currentTarget.validity.valid) save(currentTarget);
      else stop();
    },
  };
}
