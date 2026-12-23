import { tv } from '../../../utils';

import type { DataListAlign, DataListOrientation } from './root';
import type { IdsSize } from '../../../tokens/types';

export const dataListStyle = tv({
  slots: {
    root: 'grid w-full min-w-0 text-neutral-strong',
    item: 'col-span-full grid grid-cols-subgrid items-baseline gap-y-0.5',
    label: 'col-start-1 min-w-0 text-start wrap-break-word text-neutral',
    value: '-col-end-1 min-w-0 wrap-anywhere',
  },
  variants: {
    orientation: {
      horizontal: { root: 'grid-cols-[fit-content(40%)_minmax(0,1fr)]' },
      vertical: { root: 'grid-cols-[minmax(0,1fr)]' },
    } satisfies Record<DataListOrientation, object>,
    align: {
      start: { root: 'text-start' },
      end: { root: 'text-end' },
    } satisfies Record<DataListAlign, object>,
    size: {
      standard: { root: 'gap-x-6 gap-y-3 text-body-b3-regular' },
      tiny: { root: 'gap-x-4 gap-y-2 text-caption-c1-regular' },
    } satisfies Record<IdsSize, object>,
  },
  compoundVariants: [{ orientation: 'vertical', align: 'end', class: { root: 'text-start' } }],
  defaultVariants: { orientation: 'horizontal', align: 'start', size: 'standard' },
});
