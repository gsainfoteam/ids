import { cn } from '../../../utils/cn';
import { tv } from '../../../utils/tv';

const sameBoxForTextAndInput = cn('rounded-standard py-1 inset-ring-1');

export const inlineFieldStyle = tv({
  slots: {
    root: 'relative -mx-2 -my-1 inline-grid max-w-[calc(100%+1rem)] min-w-0 grid-cols-[minmax(0,auto)] align-baseline',
    preview: [
      sameBoxForTextAndInput,
      'min-w-10 cursor-text px-2 text-start inset-ring-transparent',
      'focus-ring state-layer hover:state-hover active:state-press',
      'transition-[box-shadow,--ids-state-opacity] duration-(--ids-motion-fast) motion-reduce:transition-none',
      'disabled:pointer-events-none disabled:opacity-50',
    ],
    text: 'block truncate whitespace-pre',
    input: [
      sameBoxForTextAndInput,
      'absolute inset-0 size-full min-w-0 ps-2 pe-1.5',
      'bg-field-outline text-inherit inset-ring-field-outline focus-ring',
      'placeholder:text-neutral selection:bg-primary-solid/30 selection:text-neutral-strong',
    ],
  },
  variants: {
    editing: { true: { preview: 'invisible' } },
    empty: { true: { text: 'text-neutral' } },
  },
});
