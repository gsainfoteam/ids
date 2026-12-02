'use client';

import { CodeBlockLines } from './lines';
import { useInternalCodeBlockContext } from '../context';

import type { CodePiece } from '../lib/pieces';

const OUTPUT_LANGUAGE = 'text';

type CodeBlockPieceProps = {
  piece: CodePiece;
  language: string;
  highlighted: ReadonlySet<number>;
};

export function CodeBlockPiece({ piece, language, highlighted }: CodeBlockPieceProps) {
  const { styles } = useInternalCodeBlockContext('CodeBlock');
  const { kind, text, firstLine } = piece;
  const { symbol, className, ...prompt } = piece.prompt ?? {};
  const lines = { text, firstLine, highlighted, symbol };

  if (kind === 'command')
    return (
      <kbd {...prompt} className={styles.command({ className })}>
        <CodeBlockLines {...lines} language={language} />
      </kbd>
    );

  if (kind === 'output')
    return (
      <samp className={styles.output()}>
        <CodeBlockLines {...lines} language={OUTPUT_LANGUAGE} />
      </samp>
    );

  return <CodeBlockLines {...lines} language={language} />;
}
