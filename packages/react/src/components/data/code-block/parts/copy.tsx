'use client';

import { type ComponentProps, type ReactElement } from 'react';

import { CheckIcon, ClipboardDocumentIcon } from '@heroicons/react/16/solid';

import { useInternalClipboardSupport } from '../../../../hooks/use-clipboard-support';
import { useInternalCopyFeedback } from '../../../../internal/hooks/use-copy-feedback';
import { useInternalTranslate } from '../../../../internal/translate';
import { mergeEventHandlers } from '../../../../utils';
import { Button } from '../../../action/button';
import { useInternalCodeBlockContext } from '../context';
import { nameHoldingItsText } from '../lib/copy-name';

export type CodeBlockCopyProps = Omit<ComponentProps<'button'>, 'children'> & {
  children?: ReactElement;
};

export function CodeBlockCopy({ className, children, onClick, ...props }: CodeBlockCopyProps) {
  const t = useInternalTranslate();
  const { code, language, styles } = useInternalCodeBlockContext('CodeBlock.Copy');
  const supported = useInternalClipboardSupport();
  const { copied, copy } = useInternalCopyFeedback(() => code);

  if (!supported)
    return (
      language && (
        <div aria-hidden="true" dir="ltr" className={styles.copyFrame()}>
          <span className={styles.copy()}>
            <span className={styles.language()}>{language}</span>
          </span>
        </div>
      )
    );

  const icon =
    children ??
    (copied ? <CheckIcon aria-hidden="true" /> : <ClipboardDocumentIcon aria-hidden="true" />);
  const text = copied ? t('common.copied') : language;
  const name = props['aria-label'] ?? (copied ? t('common.copied') : t('common.copy'));
  const textClass = text === undefined ? styles.status() : styles.language();

  return (
    <div dir="ltr" className={styles.copyFrame()}>
      <Button
        {...props}
        aria-label={text ? nameHoldingItsText(text, name) : name}
        data-copied={copied ? '' : undefined}
        variant={copied ? 'solid' : 'ghost'}
        colorScheme="neutral"
        size="tiny"
        className={styles.copy({ copied, className })}
        onClick={mergeEventHandlers(onClick, copy)}
      >
        <span className={styles.copyIcon({ labelled: text !== undefined })}>{icon}</span>
        {copied ? text : <span className={textClass}>{language ?? t('common.copy')}</span>}
      </Button>
      <span role="status" className={styles.status()}>
        {copied ? t('common.copied') : ''}
      </span>
    </div>
  );
}

CodeBlockCopy.displayName = 'CodeBlock.Copy';
