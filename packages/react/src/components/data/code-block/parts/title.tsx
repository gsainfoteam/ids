'use client';

import { type ComponentProps } from 'react';

import { useInternalCodeBlockContext } from '../context';
import { splitPath } from '../lib/path';

export type CodeBlockTitleProps = ComponentProps<'span'>;

export function CodeBlockTitle({ className, children, ...props }: CodeBlockTitleProps) {
  const { styles } = useInternalCodeBlockContext('CodeBlock.Title');
  const path = splitPath(children);

  return (
    <span {...props} className={styles.title({ className })}>
      {path ? (
        <span className={styles.path()}>
          <span className={styles.directory()}>{path.directory}</span>
          <span className={styles.file()}>{path.file}</span>
        </span>
      ) : (
        children
      )}
    </span>
  );
}

CodeBlockTitle.displayName = 'CodeBlock.Title';
