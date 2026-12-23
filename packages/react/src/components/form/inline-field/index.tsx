import { InlineFieldRoot, type InlineFieldProps as RootProps } from './root';
import { inlineFieldStyle } from './style';

export function InlineField(props: InlineField.Props) {
  return <InlineFieldRoot {...props} />;
}

export namespace InlineField {
  export type Props = RootProps;

  export const Style = inlineFieldStyle;
}

export type InlineFieldProps = InlineField.Props;
