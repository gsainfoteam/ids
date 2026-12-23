'use client';

import type { ComponentProps } from 'react';

import { dataListStyle } from '../style';

export type DataListValueProps = ComponentProps<'dd'>;

export function DataListValue({ className, ...rest }: DataListValueProps) {
  const { value } = dataListStyle();

  return <dd {...rest} data-data-list-value="" className={value({ className })} />;
}

DataListValue.displayName = 'DataList.Value';
