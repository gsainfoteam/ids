'use client';

import { Fragment } from 'react';

import { useInternalCodeBlockContext } from '../context';
import { useInternalHighlightedLines } from '../hooks/use-code-block';
import { rowsOf } from '../lib/diff';

type CodeBlockLinesProps = {
  text: string;
  language: string;
  firstLine: number;
  highlighted: ReadonlySet<number>;
  symbol?: string;
};

export function CodeBlockLines({
  text,
  language,
  firstLine,
  highlighted,
  symbol,
}: CodeBlockLinesProps) {
  const { styles } = useInternalCodeBlockContext('CodeBlock');
  const rows = rowsOf(useInternalHighlightedLines(text, language), language);

  return rows.map(({ change, sign, segments }, index) => (
    <Fragment key={index}>
      {index > 0 && '\n'}
      <span
        data-line={firstLine + index}
        data-change={change}
        data-highlighted={highlighted.has(firstLine + index) ? '' : undefined}
        className={styles.line()}
      >
        {symbol !== undefined && (
          <span
            aria-hidden="true"
            data-symbol={symbol}
            data-continued={index > 0 ? '' : undefined}
            className={styles.symbol()}
          />
        )}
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
  ));
}
