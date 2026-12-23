import { DataListItem, type DataListItemProps } from './parts/item';
import { DataListLabel, type DataListLabelProps } from './parts/label';
import { DataListValue, type DataListValueProps } from './parts/value';
import {
  DataListRoot,
  type DataListAlign,
  type DataListOrientation,
  type DataListProps as RootProps,
} from './root';
import { dataListStyle } from './style';

export function DataList(props: DataList.Props) {
  return <DataListRoot {...props} />;
}

export namespace DataList {
  export type Orientation = DataListOrientation;
  export type Align = DataListAlign;
  export type Props = RootProps;
  export type ItemProps = DataListItemProps;
  export type LabelProps = DataListLabelProps;
  export type ValueProps = DataListValueProps;

  export const Item = DataListItem;
  export namespace Item {
    export type Props = DataListItemProps;
  }

  export const Label = DataListLabel;
  export namespace Label {
    export type Props = DataListLabelProps;
  }

  export const Value = DataListValue;
  export namespace Value {
    export type Props = DataListValueProps;
  }

  export const Style = dataListStyle;
}

export type DataListProps = DataList.Props;
