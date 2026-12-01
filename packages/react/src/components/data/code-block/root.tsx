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
import { useInternalHighlightedLines } from './hooks/use-code-block';
import { rowsOf } from './lib/diff';
import { isPlainText } from './lib/highlight';
import { CodeBlockCopy } from './parts/copy';
import { CodeBlockFold } from './parts/fold';
import { CodeBlockLineNumbers } from './parts/line-numbers';
import { CodeBlockTitle } from './parts/title';
import { codeBlockStyle } from './style';
import { useControllableState } from '../../../hooks/use-controllable-state';
import { elementTypeOf } from '../../../utils';
import { isDevelopment } from '../../../utils/dev';
import { ScrollArea } from '../../layout/scroll-area';

import type { CodeBlock } from '.';

const withoutEdgeNewlines = (code: string) => code.replace(/^\r?\n/, '').replace(/\r?\n$/, '');

const isPart = (child: ReactNode, part: unknown): child is ReactElement =>
  isValidElement(child) && elementTypeOf(child) === part;

function splitChildren(children: ReactNode) {
  let code = '';
  let title: ReactElement | undefined;
  let copy: ReactElement | undefined;
  let lineNumbers = false;

  Children.toArray(children).forEach((child) => {
    if (typeof child === 'string' || typeof child === 'number') code += String(child);
    else if (isPart(child, CodeBlockTitle)) title = child;
    else if (isPart(child, CodeBlockCopy)) copy = child;
    else if (isPart(child, CodeBlockLineNumbers)) lineNumbers = true;
    else if (isDevelopment)
      console.warn(
        'CodeBlock: children take the code as a string, `CodeBlock.Title`, `CodeBlock.LineNumbers` and `CodeBlock.Copy`.',
      );
  });

  return { code: withoutEdgeNewlines(code.replace(/\r\n/g, '\n')), title, copy, lineNumbers };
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
  const { code, title, copy, lineNumbers } = splitChildren(children);
  const lines = useInternalHighlightedLines(code, language);
  const highlighted = new Set(highlight);
  const preId = useId();
  const [expanded, setExpanded] = useControllableState({
    value: expandedProp,
    defaultValue: defaultExpanded,
    onValueChange: onExpandedChange,
  });
  const hiddenLines = collapsedLines == null ? 0 : Math.max(0, lines.length - collapsedLines);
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
  const digits = String(lines.length).length;
  const copyLength = { '--code-block-copy-length': label?.length ?? 0 } as CSSProperties;

  return (
    <CodeBlockContext value={{ code, language: label, styles }}>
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
                {rowsOf(lines, language).map(({ change, sign, segments }, index) => (
                  <Fragment key={index}>
                    {index > 0 && '\n'}
                    <span
                      data-line={index + 1}
                      data-change={change}
                      data-highlighted={highlighted.has(index + 1) ? '' : undefined}
                      className={styles.line()}
                    >
                      {sign && (
                        <span data-token={sign.token} className={styles.sign()}>
                          {sign.text}
                        </span>
                      )}
                      {segments.map((segment, at) =>
                        segment.token ? (
                          <span key={at} data-token={segment.token}>
                            {segment.text}
                          </span>
                        ) : (
                          segment.text
                        ),
                      )}
                    </span>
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
