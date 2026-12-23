'use client';

import type { ComponentProps } from 'react';

import { dataListStyle } from '../style';

export type DataListItemProps = ComponentProps<'div'>;

export function DataListItem({ className, ...rest }: DataListItemProps) {
  const { item } = dataListStyle();

  return <div {...rest} data-data-list-item="" className={item({ className })} />;
}

DataListItem.displayName = 'DataList.Item';
