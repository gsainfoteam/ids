'use client';

import { useId, type ComponentProps, type CSSProperties, type FocusEvent, type Ref } from 'react';

import { useInternalInlineField } from './hooks/use-inline-field';
import { inlineFieldStyle } from './style';
import { FormValue } from '../../../internal/parts/form-value';
import { isInvalid } from '../../../internal/text-control';
import { mergeProps, mergeRefs } from '../../../utils';

export type InlineFieldProps = Omit<
  ComponentProps<'input'>,
  | 'value'
  | 'defaultValue'
  | 'onChange'
  | 'children'
  | 'size'
  | 'color'
  | 'readOnly'
  | 'className'
  | 'style'
  | 'ref'
> & {
  value?: string;
  defaultValue?: string;
  onValueChange?: (value: string) => void;
  editing?: boolean;
  defaultEditing?: boolean;
  onEditingChange?: (editing: boolean) => void;
  className?: string;
  style?: CSSProperties;
  ref?: Ref<HTMLButtonElement>;
};

const NO_BREAK_SPACE = '\u00a0';

export function InlineFieldRoot({
  value,
  defaultValue,
  onValueChange,
  editing,
  defaultEditing,
  onEditingChange,
  id,
  name,
  form,
  disabled = false,
  required = false,
  placeholder,
  onBlur,
  className,
  style,
  ref,
  ...native
}: InlineFieldProps) {
  const field = useInternalInlineField({
    value,
    defaultValue,
    onValueChange,
    editing,
    defaultEditing,
    onEditingChange,
    disabled,
  });
  const generatedId = `ids-inline-field-${useId()}`;
  const previewId = id ?? generatedId;
  const textId = `${generatedId}-text`;

  const { 'aria-label': label, 'aria-labelledby': labelledby } = native;
  const labelId = labelledby ?? (label ? previewId : undefined);
  const invalid = isInvalid(native['aria-invalid']);

  const shown = field.editing ? field.draft : field.value;
  const styles = inlineFieldStyle({ editing: field.editing, empty: shown === '' });

  return (
    <span
      data-inline-field=""
      data-editing={field.editing ? '' : undefined}
      className={styles.root({ className })}
      style={style}
      onBlur={(event: FocusEvent<HTMLElement>) => {
        const movedWithinTheField = event.currentTarget.contains(event.relatedTarget);
        if (!movedWithinTheField) onBlur?.(event as FocusEvent<HTMLInputElement>);
      }}
    >
      <button
        ref={mergeRefs(field.previewRef, ref)}
        type="button"
        id={previewId}
        form={form}
        disabled={disabled}
        aria-label={label}
        aria-labelledby={labelId ? `${labelId} ${textId}` : undefined}
        aria-describedby={native['aria-describedby']}
        data-invalid={invalid ? '' : undefined}
        className={styles.preview()}
        onClick={field.start}
      >
        <span id={textId} className={styles.text()}>
          {shown || placeholder || NO_BREAK_SPACE}
        </span>
      </button>
      {field.editing && (
        <input
          {...mergeProps(native, {
            ref: field.inputRef,
            onKeyDown: field.onInputKeyDown,
            onBlur: field.onInputBlur,
          })}
          form={form}
          required={required}
          placeholder={placeholder}
          value={field.draft}
          onChange={(event) => field.type(event.currentTarget.value)}
          data-inline-field-draft=""
          className={styles.input()}
        />
      )}
      <FormValue
        name={name}
        form={form}
        value={field.value}
        required={required}
        disabled={disabled}
        anchor={field.previewRef}
      />
    </span>
  );
}
