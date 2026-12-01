'use client';

import {
  Children,
  Fragment,
  isValidElement,
  useId,
  type CSSProperties,
  type ReactElement,
  type ReactNode,
} from 'react';

import { CodeBlockContext } from './context';
import { isPlainText } from './lib/highlight';
import { copiedTextOf, lineCountOfPieces, piecesOf, type CodeText } from './lib/pieces';
import { CodeBlockCopy } from './parts/copy';
import { CodeBlockFold } from './parts/fold';
import { CodeBlockLineNumbers } from './parts/line-numbers';
import { CodeBlockPiece } from './parts/piece';
import { CodeBlockPrompt, type CodeBlockPromptProps } from './parts/prompt';
import { CodeBlockTitle } from './parts/title';
import { codeBlockStyle } from './style';
import { useControllableState } from '../../../hooks/use-controllable-state';
import { elementTypeOf } from '../../../utils';
import { isDevelopment } from '../../../utils/dev';
import { ScrollArea } from '../../layout/scroll-area';

import type { CodeBlock } from '.';

const isPart = (child: ReactNode, part: unknown): child is ReactElement =>
  isValidElement(child) && elementTypeOf(child) === part;

const isPrompt = (child: ReactNode): child is ReactElement<CodeBlockPromptProps> =>
  isPart(child, CodeBlockPrompt);

const isText = (child: ReactNode) => typeof child === 'string' || typeof child === 'number';

function promptText({ symbol = '$', children, ...prompt }: CodeBlockPromptProps): CodeText {
  const parts = Children.toArray(children);

  if (isDevelopment && !parts.every(isText))
    console.warn('CodeBlock.Prompt: children take the command as a string.');

  return { text: parts.filter(isText).join(''), prompt: { ...prompt, symbol } };
}

function appendText(texts: CodeText[], text: string) {
  const last = texts.at(-1);
  if (last && !last.prompt) last.text += text;
  else texts.push({ text });
}

function splitChildren(children: ReactNode) {
  const texts: CodeText[] = [];
  let title: ReactElement | undefined;
  let copy: ReactElement | undefined;
  let lineNumbers = false;

  Children.toArray(children).forEach((child) => {
    if (isText(child)) appendText(texts, String(child));
    else if (isPrompt(child)) texts.push(promptText(child.props));
    else if (isPart(child, CodeBlockTitle)) title = child;
    else if (isPart(child, CodeBlockCopy)) copy = child;
    else if (isPart(child, CodeBlockLineNumbers)) lineNumbers = true;
    else if (isDevelopment)
      console.warn(
        'CodeBlock: children take the code as a string, `CodeBlock.Prompt`, `CodeBlock.Title`, `CodeBlock.LineNumbers` and `CodeBlock.Copy`.',
      );
  });

  return { pieces: piecesOf(texts), title, copy, lineNumbers };
}

export function CodeBlockRoot({
  children,
  language = 'text',
  highlight,
  variant = 'soft',
  collapsedLines,
  expanded: expandedProp,
  defaultExpanded = false,
  onExpandedChange,
  className,
  style,
  ...rest
}: CodeBlock.Props) {
  const { pieces, title, copy, lineNumbers } = splitChildren(children);
  const lineCount = lineCountOfPieces(pieces);
  const highlighted = new Set(highlight);
  const preId = useId();
  const [expanded, setExpanded] = useControllableState({
    value: expandedProp,
    defaultValue: defaultExpanded,
    onValueChange: onExpandedChange,
  });
  const hiddenLines = collapsedLines == null ? 0 : Math.max(0, lineCount - collapsedLines);
  const foldable = hiddenLines > 0;
  const collapsed = foldable && !expanded;
  const label = isPlainText(language) ? undefined : language;
  const styles = codeBlockStyle({
    variant,
    lineNumbers,
    captioned: title != null,
    labelled: label !== undefined,
    collapsed,
  });
  const digits = String(lineCount).length;
  const copyLength = { '--code-block-copy-length': label?.length ?? 0 } as CSSProperties;

  return (
    <CodeBlockContext value={{ code: copiedTextOf(pieces), language: label, styles }}>
      <figure
        {...rest}
        data-variant={variant}
        data-language={language}
        data-line-numbers={lineNumbers ? '' : undefined}
        data-collapsed={collapsed ? '' : undefined}
        className={styles.root({ className })}
        style={style}
      >
        {(title || label) && (
          <figcaption dir="ltr" className={styles.caption()} style={copyLength}>
            {title}
            {label && <span className={styles.status()}>{label}</span>}
          </figcaption>
        )}
        {copy ?? <CodeBlockCopy />}
        <ScrollArea dir="ltr" orientation="horizontal" fade="x" className={styles.scroller()}>
          <ScrollArea.Viewport asChild>
            <pre
              id={preId}
              dir="ltr"
              className={styles.pre()}
              style={{ '--code-block-collapsed-lines': collapsedLines } as CSSProperties}
            >
              <code
                className={styles.code()}
                style={{ '--code-block-digits': digits, ...copyLength } as CSSProperties}
              >
                {pieces.map((piece, index) => (
                  <Fragment key={index}>
                    {index > 0 && '\n'}
                    <CodeBlockPiece piece={piece} language={language} highlighted={highlighted} />
                  </Fragment>
                ))}
              </code>
            </pre>
          </ScrollArea.Viewport>
        </ScrollArea>
        {foldable && (
          <CodeBlockFold
            className={styles.fold()}
            controls={preId}
            expanded={expanded}
            onExpandedChange={setExpanded}
          />
        )}
      </figure>
    </CodeBlockContext>
  );
}
