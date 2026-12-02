import { cn, tv } from '../../../utils';

export const codeTokens = cn(
  '[&_[data-token=comment]]:text-neutral [&_[data-token=comment]]:italic',
  '[&_[data-token=keyword]]:text-primary',
  '[&_[data-token=string]]:text-success',
  '[&_[data-token=inserted]]:text-success',
  '[&_[data-token=number]]:text-warning',
  '[&_[data-token=function]]:text-tertiary',
  '[&_[data-token=property]]:text-secondary',
  '[&_[data-token=tag]]:text-secondary',
  '[&_[data-token=deleted]]:text-danger',
  '[&_[data-token=punctuation]]:text-neutral',
);

const codeText = cn('font-mono text-body-b3-regular leading-b2');

const revealsCopyIcon = cn(
  '[--code-block-copy-shown:0]',
  'group-hover/code-block:[--code-block-copy-shown:1]',
  'has-focus-visible:[--code-block-copy-shown:1] has-data-copied:[--code-block-copy-shown:1]',
  '[@media(hover:none)]:[--code-block-copy-shown:1]',
);

const touchTarget = cn(
  "[@media(hover:none)]:after:absolute [@media(hover:none)]:after:-inset-2.25 [@media(hover:none)]:after:content-['']",
);

const edgeInForcedColors = cn('forced-colors:outline-1 forced-colors:-outline-offset-1');

export const codeBlockStyle = tv({
  slots: {
    root: [
      'group/code-block relative isolate flex w-full min-w-0 flex-col',
      'rounded-container whitespace-pre text-neutral-strong',
      edgeInForcedColors,
    ],
    caption: '',
    title: ['min-w-0 truncate', codeText],
    path: 'flex min-w-0',
    directory: 'min-w-0 shrink-[9999] truncate text-neutral',
    file: 'min-w-0 truncate',
    language: 'font-mono',
    copyFrame: [
      'pointer-events-none absolute end-0 top-3.25 z-1 flex ps-6 pe-2',
      'transition-opacity duration-(--ids-motion-fast) motion-reduce:transition-none',
      revealsCopyIcon,
    ],
    copy: [
      'pointer-events-auto relative inline-flex h-6.5 items-center gap-0 rounded-full px-2',
      'text-caption-c1-regular whitespace-nowrap select-none',
      touchTarget,
    ],
    copyIcon: [
      'inline-flex shrink-0 overflow-hidden',
      'transition-[width,margin,opacity,scale] duration-(--ids-motion-fast) ease-out motion-reduce:transition-none',
    ],
    status: 'sr-only',
    scroller: 'min-w-0 rounded-[inherit] [--scroll-area-fade-size:--spacing(4)]',
    pre: [
      'rounded-[inherit] py-3.5 [white-space:inherit]',
      'rtl:[--scroll-area-fade-x-direction:to_right]',
      codeText,
    ],
    code: ['block w-fit min-w-full wrap-anywhere [--code-block-gutter:0px]', codeTokens],
    line: [
      'relative inline-block min-h-lh w-full pe-4 align-top',
      'ps-[calc(--spacing(4)+var(--code-block-gutter))]',
      'data-highlighted:state-layer data-highlighted:state-hover',
      "data-highlighted:after:absolute data-highlighted:after:inset-y-0 data-highlighted:after:start-0 data-highlighted:after:content-['']",
      'data-highlighted:after:border-s-2 data-highlighted:after:border-current',
      'data-[change=inserted]:bg-success-soft data-[change=deleted]:bg-danger-soft',
    ],
    sign: 'inline-block w-[2ch]',
    command: 'font-mono',
    output: 'font-mono text-neutral',
    symbol: [
      'text-neutral before:me-[1ch] before:content-[attr(data-symbol)]',
      'data-continued:invisible',
    ],
    fold: 'flex justify-center',
  },
  variants: {
    variant: {
      outline: {
        root: 'p-px inset-ring-1 inset-ring-neutral',
        copyFrame: 'end-px top-3.5 pe-1.75',
      },
      soft: {
        root: 'bg-neutral-soft',
      },
    },
    lineNumbers: {
      true: {
        code: [
          '[counter-reset:line]',
          '[--code-block-gutter:calc(var(--code-block-digits)*1ch+--spacing(4))]',
        ],
        line: [
          '[counter-increment:line]',
          "before:content-[counter(line)_/_'']",
          'before:-ms-(--code-block-gutter) before:inline-block before:w-[calc(var(--code-block-digits)*1ch)]',
          'before:me-4 before:text-end before:text-neutral before:select-none',
        ],
      },
    },
    captioned: {
      true: {
        caption: [
          'flex min-w-0 ps-4 pt-3.5 pe-[calc(var(--code-block-copy-length)*1ch+--spacing(12))]',
          codeText,
        ],
        pre: 'pt-1.5',
      },
      false: {
        caption: 'sr-only',
        line: 'data-[line=1]:pe-[calc(var(--code-block-copy-length)*1ch+--spacing(17))]',
      },
    },
    labelled: {
      true: {
        copyIcon: [
          'w-[calc(var(--code-block-copy-shown)*var(--ids-size-icon-tiny))]',
          'me-[calc(var(--code-block-copy-shown)*--spacing(1.5))]',
          'scale-[calc(0.75+var(--code-block-copy-shown)*0.25)] opacity-(--code-block-copy-shown)',
        ],
      },
      false: {
        copyFrame: 'opacity-(--code-block-copy-shown)',
      },
    },
    copied: {
      false: {
        copy: 'text-neutral data-hovered:text-neutral-strong focus-visible:text-neutral-strong focus-visible:state-hover',
      },
    },
    collapsed: {
      true: {
        pre: 'max-h-[calc((var(--code-block-collapsed-lines)+1)*1lh+--spacing(3.5))]',
        code: [
          '[--code-block-collapsed-height:calc((var(--code-block-collapsed-lines)+1)*1lh)]',
          '[--code-block-fade:min(4lh,var(--code-block-collapsed-height)/2)]',
          '[mask-image:linear-gradient(to_bottom,#000_calc(var(--code-block-collapsed-height)-var(--code-block-fade)),transparent_calc(var(--code-block-collapsed-height)-0.5lh))]',
        ],
        fold: 'absolute inset-x-0 bottom-1 z-1',
      },
      false: {
        fold: 'pb-3.5',
      },
    },
  },
  compoundVariants: [
    {
      captioned: false,
      variant: 'outline',
      class: {
        copyFrame:
          '[background-image:linear-gradient(to_right,transparent,var(--ids-bg-current)_--spacing(6))]',
      },
    },
    {
      captioned: false,
      variant: 'soft',
      class: {
        copyFrame:
          '[background-image:linear-gradient(to_right,transparent,var(--ids-color-bg-neutral-soft)_--spacing(6))]',
      },
    },
  ],
  defaultVariants: {
    variant: 'soft',
    lineNumbers: false,
    captioned: true,
    labelled: true,
    copied: false,
    collapsed: false,
  },
});
