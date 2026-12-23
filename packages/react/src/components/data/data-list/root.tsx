'use client';

import type { ComponentProps } from 'react';

import { dataListStyle } from './style';

import type { IdsSize } from '../../../tokens/types';

export type DataListOrientation = 'horizontal' | 'vertical';
export type DataListAlign = 'start' | 'end';

export type DataListProps = ComponentProps<'dl'> & {
  size?: IdsSize;
  orientation?: DataListOrientation;
  align?: DataListAlign;
};

export function DataListRoot({
  size = 'standard',
  orientation = 'horizontal',
  align = 'start',
  className,
  ...rest
}: DataListProps) {
  const { root } = dataListStyle({ size, orientation, align });

  return (
    <dl
      {...rest}
      data-data-list=""
      data-size={size}
      data-orientation={orientation}
      data-align={align}
      className={root({ className })}
    />
  );
}
