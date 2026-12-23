'use client';

import type { ComponentProps } from 'react';

import { dataListStyle } from '../style';

export type DataListLabelProps = ComponentProps<'dt'>;

export function DataListLabel({ className, ...rest }: DataListLabelProps) {
  const { label } = dataListStyle();

  return <dt {...rest} data-data-list-label="" className={label({ className })} />;
}

DataListLabel.displayName = 'DataList.Label';
